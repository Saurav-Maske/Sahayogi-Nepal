import { corsHeaders, fail, ok } from "../_shared/cors.ts";
import { adminClient, clientIp, recordAttempt, sha256, tooMany } from "../_shared/auth.ts";

declare const Deno: {
  env: { get(name: string): string | undefined };
  serve(handler: (req: Request) => Response | Promise<Response>): void;
};

const MAX_AUDIO_BYTES = 5 * 1024 * 1024;
const acceptedMimeTypes = new Set(["audio/mp4", "audio/aac", "audio/m4a"]);

function base64Encode(bytes: Uint8Array): string {
  let binary = "";
  const chunkSize = 0x8000;
  for (let offset = 0; offset < bytes.length; offset += chunkSize) {
    binary += String.fromCharCode(...bytes.subarray(offset, offset + chunkSize));
  }
  return btoa(binary);
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return fail("method_not_allowed", "POST only", 405);

  const contentLength = Number(req.headers.get("content-length") ?? 0);
  if (contentLength > 7 * 1024 * 1024) {
    return fail("audio_too_large", "The recording is too large. Record a shorter answer.", 413);
  }

  let body: Record<string, unknown>;
  try {
    const value = await req.json();
    if (!value || typeof value !== "object" || Array.isArray(value)) {
      return fail("bad_json", "Invalid request body.");
    }
    body = value as Record<string, unknown>;
  } catch {
    return fail("bad_json", "Invalid request body.");
  }

  const action = typeof body.action === "string" ? body.action : "transcribe";
  if (action !== "transcribe" && action !== "synthesize") {
    return fail("unsupported_action", "The requested speech action is not supported.", 400);
  }

  let text = "";
  let mimeType = "";
  let audio: Uint8Array | null = null;
  if (action === "synthesize") {
    text = typeof body.text === "string" ? body.text.trim() : "";
    if (!text || text.length > 1000) {
      return fail("invalid_text", "The spoken prompt is empty or too long.", 400);
    }
  } else {
    const encoded = typeof body.audio_base64 === "string" ? body.audio_base64 : "";
    if (!encoded || encoded.length > Math.ceil(MAX_AUDIO_BYTES * 4 / 3) + 8) {
      return fail("audio_too_large", "The recording is empty or too large.", 413);
    }
    mimeType = typeof body.mime_type === "string" ? body.mime_type : "";
    if (!acceptedMimeTypes.has(mimeType)) {
      return fail("unsupported_audio", "The recording format is not supported.", 415);
    }
    try {
      audio = Uint8Array.from(atob(encoded), (character) => character.charCodeAt(0));
    } catch {
      return fail("invalid_audio", "The recording could not be read.");
    }
    if (audio.length === 0 || audio.length > MAX_AUDIO_BYTES) {
      return fail("audio_too_large", "The recording is empty or too large.", 413);
    }
  }

  const ip = clientIp(req);
  const sb = adminClient();
  const ipHash = await sha256(ip);
  if (await tooMany(sb, {
    kind: "form_ai",
    identHash: ipHash,
    ip,
    identMax: 24,
    ipMax: 60,
    windowMin: 60,
  })) {
    return fail("too_many_requests", "Voice help is temporarily limited. Try again later.", 429);
  }
  await recordAttempt(sb, "form_ai", ipHash, ip);

  if (action === "synthesize") {
    const apiKey = Deno.env.get("ELEVENLABS_API_KEY");
    const voiceId = Deno.env.get("ELEVENLABS_VOICE_ID");
    if (!apiKey || !voiceId) {
      return fail("speech_unavailable", "AI voice playback is not configured yet.", 503);
    }
    try {
      const response = await fetch(
        `https://api.elevenlabs.io/v1/text-to-speech/${encodeURIComponent(voiceId)}?output_format=mp3_44100_128`,
        {
          method: "POST",
          headers: {
            "xi-api-key": apiKey,
            "content-type": "application/json",
            accept: "audio/mpeg",
          },
          body: JSON.stringify({
            text,
            model_id: "eleven_multilingual_v2",
            voice_settings: {
              stability: 0.5,
              similarity_boost: 0.75,
              style: 0.2,
              use_speaker_boost: true,
            },
          }),
          signal: AbortSignal.timeout(45_000),
        },
      );
      if (!response.ok) {
        console.error("speech-api TTS provider status:", response.status);
        return fail("speech_generation_failed", "Could not generate the spoken prompt.", 502);
      }
      const generatedAudio = new Uint8Array(await response.arrayBuffer());
      if (generatedAudio.length === 0 || generatedAudio.length > 5 * 1024 * 1024) {
        return fail("speech_generation_failed", "The generated audio was empty or too large.", 502);
      }
      return ok({ audio_base64: base64Encode(generatedAudio), mime_type: "audio/mpeg" });
    } catch (error) {
      console.error("speech-api TTS failed:", error instanceof Error ? error.message : "unknown error");
      return fail("speech_generation_failed", "Could not generate the spoken prompt.", 502);
    }
  }

  const apiKey = Deno.env.get("SARVAM_API_KEY");
  if (!apiKey) return fail("speech_unavailable", "Speech recognition is not configured yet.", 503);

  try {
    const form = new FormData();
    form.set("model", "saaras:v4");
    form.set("mode", "translate");
    form.set("language_code", "ne-IN");
    const audioBuffer = new ArrayBuffer(audio.byteLength);
    new Uint8Array(audioBuffer).set(audio!);
    form.set("file", new Blob([audioBuffer], { type: mimeType }), "recording.m4a");
    const response = await fetch("https://api.sarvam.ai/speech-to-text", {
      method: "POST",
      headers: { "api-subscription-key": apiKey },
      body: form,
      signal: AbortSignal.timeout(90_000),
    });
    if (!response.ok) {
      console.error("speech-api provider status:", response.status);
      return fail("speech_failed", "Could not recognize the recording. Try again.", 502);
    }
    const result = await response.json();
    const transcript = typeof result?.transcript === "string" ? result.transcript.trim() : "";
    if (!transcript) return fail("empty_transcript", "No speech was recognized.");
    return ok({ transcript });
  } catch (error) {
    console.error("speech-api failed:", error instanceof Error ? error.message : "unknown error");
    return fail("speech_failed", "Could not recognize the recording. Try again.", 502);
  }
});
