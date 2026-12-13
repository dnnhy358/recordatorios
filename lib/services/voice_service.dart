import 'dart:async';

import 'package:speech_to_text/speech_to_text.dart';

/// Dictado por voz para crear recordatorios (procesado en el dispositivo).
class VoiceService {
  VoiceService._();
  static final VoiceService instance = VoiceService._();

  final SpeechToText _speech = SpeechToText();
  bool _available = false;

  bool get isListening => _speech.isListening;
  bool get isAvailable => _available;

  Future<bool> init() async {
    _available = await _speech.initialize(
      onError: (_) {},
      onStatus: (_) {},
    );
    return _available;
  }

  /// Escucha y entrega el texto transcrito a [onResult].
  Future<void> listen({
    required void Function(String text, bool isFinal) onResult,
    String localeId = 'es_ES',
  }) async {
    if (!_available) await init();
    if (!_available) return;
    await _speech.listen(
      localeId: localeId,
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 4),
      onResult: (r) => onResult(r.recognizedWords, r.finalResult),
    );
  }

  Future<void> stop() => _speech.stop();
  Future<void> cancel() => _speech.cancel();
}
