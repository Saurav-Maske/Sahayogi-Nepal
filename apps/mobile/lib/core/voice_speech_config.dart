import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';

import 'api.dart';

/// Requests Nepali/English spoken prompts from the server-side TTS proxy.
/// The ElevenLabs credential never leaves the Supabase Edge Function.
class VoiceSpeechConfig {
  static final AudioPlayer _player = AudioPlayer();

  static Future<void> speak(String text) async {
    final result = await Api.synthesizeSpeech(text);
    if (!result.ok || result.data == null) {
      throw StateError(result.errorMessage ?? 'Could not generate spoken prompt.');
    }

    final encoded = result.data!['audio_base64'];
    if (encoded is! String || encoded.isEmpty) {
      throw const FormatException('The voice service returned no audio.');
    }

    await _player.stop();
    final completed = _player.onPlayerComplete.first;
    await _player.play(
      BytesSource(
        base64Decode(encoded),
        mimeType: result.data!['mime_type']?.toString() ?? 'audio/mpeg',
      ),
    );
    await completed.timeout(const Duration(minutes: 1));
  }

  static Future<void> stop() => _player.stop();

  static Future<void> dispose() => _player.dispose();
}
