import 'dart:convert';
import 'dart:io';

import 'api.dart';

/// Sends recorded speech to the server-side speech proxy.
/// The Sarvam API key stays in the Supabase Edge Function environment.
class VoiceTranscriptionConfig {
  static Future<String> transcribe(File audioFile) async {
    if (!await audioFile.exists() || await audioFile.length() == 0) {
      throw StateError('The voice recording is empty.');
    }
    if (await audioFile.length() > 5 * 1024 * 1024) {
      throw StateError('The recording is too large. Record a shorter answer.');
    }

    final result = await Api.transcribeSpeech(
      base64Encode(await audioFile.readAsBytes()),
    );
    if (!result.ok || result.data == null) {
      throw HttpException(
        result.errorMessage ?? 'Sarvam speech recognition failed.',
      );
    }
    final transcript = result.data!['transcript']?.toString().trim();
    if (transcript == null || transcript.isEmpty) {
      throw const FormatException('No speech was recognized.');
    }
    return transcript;
  }
}
