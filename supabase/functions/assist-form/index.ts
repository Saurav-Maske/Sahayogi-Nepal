import { corsHeaders, fail, ok } from "../_shared/cors.ts";
import { adminClient, clientIp, readJson, recordAttempt, sha256, tooMany } from "../_shared/auth.ts";

declare const Deno: {
  env: { get(name: string): string | undefined };
  serve(handler: (req: Request) => Response | Promise<Response>): void;
};

const choices: Record<string, string[]> = {
  resource_request: ["Food", "Drinking Water", "Medicine", "Clothing", "Temporary Shelter"],
  donation_offer: ["Food supplies", "Drinking water", "Medicine", "Clothing", "Temporary shelter"],
  health: ["Health Worker", "Transport Manpower", "Human Manpower"],
};
const clampText = (value: unknown, max: number) =>
  typeof value === "string" ? value.trim().slice(0, max) : "";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return fail("method_not_allowed", "POST only", 405);
  const body = await readJson(req);
  if (!body) return fail("bad_json", "Invalid JSON.");

  const formType = String(body.form_type ?? "");
  const allowed = choices[formType];
  if (!allowed) return fail("invalid_form", "This form type is not supported.");
  const message = clampText(body.message, 2000);
  if (message.length < 2) return fail("empty_message", "Describe what you need first.");

  const ip = clientIp(req);
  const sb = adminClient();
  const ipHash = await sha256(ip);
  if (await tooMany(sb, { kind: "form_ai", identHash: ipHash, ip, identMax: 12, ipMax: 30, windowMin: 60 })) {
    return fail("too_many_requests", "AI form help is temporarily limited. Try again later.", 429);
  }
  await recordAttempt(sb, "form_ai", ipHash, ip);

  const apiKey = Deno.env.get("GEMINI_API_KEY");
  if (!apiKey) return fail("assistant_unavailable", "AI form help is not configured yet.", 503);

  const formDefinition = formType === "health"
    ? { fields: ["requester_name", "requester_phone", "affected_people", "assistance_type", "volunteers_needed"], choices: allowed }
    : { fields: ["requester_name", "requester_phone", ...(formType === "resource_request" ? ["affected_people"] : []), "items"], choices: allowed };
  const systemPrompt = `You help fill a fixed disaster-relief mobile form. The form type is ${formType}. Return only a JSON object with keys from this exact field list: ${formDefinition.fields.join(", ")}. Never invent information. Preserve names as supplied, including Nepali script or mixed language. Normalize phone digits to ASCII digits while preserving an optional +977 prefix. Return category/type values only from this exact list: ${allowed.join(" | ")}. Convert quantities and people counts written with Nepali or English numerals into positive integers. Leave unknown text fields as empty strings; use null for an unknown count/type. Do not infer or return location, urgency, notes, instructions, extra fields, or form layout. If multiple items are explicitly described, return them as items; otherwise at most one item. Each item must have only category and quantity.`;
  const userPrompt = `User's description (may be English, Nepali, or mixed):\n${message}\n\nAllowed fields and choices:\n${JSON.stringify(formDefinition)}`;
  try {
    const primaryModel = Deno.env.get("GEMINI_MODEL") ?? "gemini-3.8-flash";
    const fallbackModel = Deno.env.get("GEMINI_FALLBACK_MODEL") ?? "gemini-3.5-flash-lite";
    const models = primaryModel === fallbackModel
      ? [primaryModel]
      : [primaryModel, fallbackModel];
    let response: Response | null = null;
    let responseModel = primaryModel;
    let networkFailureName: string | null = null;

    for (let modelIndex = 0; modelIndex < models.length; modelIndex++) {
      const model = models[modelIndex];
      responseModel = model;
      const attempts = modelIndex === 0 ? 2 : 1;
      for (let attempt = 0; attempt < attempts; attempt++) {
        response = null;
        try {
          response = await fetch(
            `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(model)}:generateContent`,
            {
              method: "POST",
              headers: { "x-goog-api-key": apiKey, "Content-Type": "application/json" },
              body: JSON.stringify({
                systemInstruction: { parts: [{ text: systemPrompt }] },
                contents: [{ role: "user", parts: [{ text: userPrompt }] }],
                generationConfig: {
                  temperature: 0,
                  responseMimeType: "application/json",
                },
              }),
              signal: AbortSignal.timeout(30000),
            },
          );
          networkFailureName = null;
        } catch (error) {
          networkFailureName = error instanceof Error ? error.name : "UnknownError";
          console.warn("assist-form Gemini request did not connect:", JSON.stringify({
            model,
            attempt: attempt + 1,
            errorName: networkFailureName,
          }));
          if (attempt < attempts - 1) {
            await new Promise((resolve) => setTimeout(resolve, 500));
            continue;
          }
          break;
        }
        if (response.ok || response.status !== 503 || attempt === attempts - 1) break;

        const retryAfterSeconds = Number(response.headers.get("Retry-After"));
        const delayMs = Number.isFinite(retryAfterSeconds) && retryAfterSeconds > 0
          ? Math.min(retryAfterSeconds * 1000, 5000)
          : 750 * (attempt + 1);
        console.warn("assist-form Gemini temporary overload; retrying:", JSON.stringify({
          model,
          attempt: attempt + 1,
          delayMs,
        }));
        if (response.body) await response.body.cancel().catch(() => {});
        await new Promise((resolve) => setTimeout(resolve, delayMs));
      }
      if (!response) continue;
      if (response.ok || response.status !== 503) break;
      console.warn("assist-form Gemini model unavailable; trying fallback:", JSON.stringify({
        model,
        fallbackModel: models[modelIndex + 1] ?? null,
      }));
    }

    if (!response) {
      const timeout = networkFailureName === "TimeoutError";
      return fail(
        timeout ? "gemini_timeout" : "gemini_connection_failed",
        timeout
          ? "Gemini took too long to respond. Please try again."
          : "Could not connect to Gemini after retrying. Check the assist-form function logs.",
        502,
      );
    }
    if (!response.ok) {
      const providerError = await response.json().catch(() => null);
      const providerMessage = clampText(providerError?.error?.message, 400);
      console.error("assist-form Gemini error:", JSON.stringify({
        httpStatus: response.status,
        model: responseModel,
        providerCode: providerError?.error?.status ?? null,
        providerMessage: providerMessage || null,
      }));
      return fail(
        "assistant_failed",
        `Gemini request failed (HTTP ${response.status}). Check the assist-form function logs.`,
        502,
      );
    }
    const completion = await response.json();
    const generatedText = completion?.candidates?.[0]?.content?.parts
      ?.map((part: { text?: string }) => part.text ?? "")
      .join("") ?? "";
    if (!generatedText.trim()) {
      console.error("assist-form Gemini returned no text:", JSON.stringify({
        finishReason: completion?.candidates?.[0]?.finishReason ?? null,
        promptFeedback: completion?.promptFeedback?.blockReason ?? null,
      }));
      return fail("assistant_empty_response", "Gemini returned no form suggestions. Try recording again.", 502);
    }
    const raw = JSON.parse(generatedText);
    const result: Record<string, unknown> = {
      requester_name: clampText(raw.requester_name, 120),
      requester_phone: clampText(raw.requester_phone, 32),
    };
    if (formType === "health") {
      result.affected_people = Number.isInteger(raw.affected_people) && raw.affected_people > 0 && raw.affected_people <= 100000 ? raw.affected_people : null;
      result.assistance_type = allowed.includes(raw.assistance_type) ? raw.assistance_type : null;
      result.volunteers_needed = Number.isInteger(raw.volunteers_needed) && raw.volunteers_needed > 0 && raw.volunteers_needed <= 100 ? raw.volunteers_needed : null;
    } else {
      if (formType === "resource_request") {
        result.affected_people = Number.isInteger(raw.affected_people) && raw.affected_people > 0 && raw.affected_people <= 100000 ? raw.affected_people : null;
      }
      result.items = (Array.isArray(raw.items) ? raw.items : []).slice(0, 20).flatMap((item: any) => {
        const category = allowed.includes(item?.category) ? item.category : null;
        const quantity = Number.isInteger(item?.quantity) && item.quantity > 0 && item.quantity <= 1000000 ? item.quantity : null;
        return category || quantity ? [{ category, quantity }] : [];
      });
    }
    return ok({ form_type: formType, suggestions: result });
  } catch (error) {
    const reason = error instanceof Error ? error.message.slice(0, 300) : "unknown error";
    console.error("assist-form failed:", reason);
    const errorName = error instanceof Error ? error.name : "";
    const message = errorName === "SyntaxError"
      ? "Gemini returned an unreadable response. Please try again."
      : errorName === "TimeoutError"
      ? "Gemini took too long to respond. Please try again."
      : "Gemini form suggestions failed. Check the assist-form function logs and try again.";
    return fail(
      "assistant_failed",
      message,
      502,
    );
  }
});
