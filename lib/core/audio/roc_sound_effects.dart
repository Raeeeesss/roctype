import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:roc_type/core/constants/roc_constants.dart';

/// **RocType Sonic Earcon Synthesizer (`RocSoundEffects`)**
///
/// Built on Brewster, Wright & Edwards' structured musical earcon HCI guidelines:
/// - Synthesizes pure 44,100 Hz 16-bit mono PCM `.wav` buffers in memory (`< 1.5 ms`),
///   requiring **zero external copyrighted audio files**.
/// - Plays on iOS via `NativeSpeechEngine.playSynthesizedEarcon` using `.ambient`
///   `AVAudioSession` with `.mixWithOthers` so it automatically respects the
///   hardware Silent switch, never interrupts background music, and never collides
///   with active microphone capture.
abstract final class RocSoundEffects {
  static const MethodChannel _channel =
      MethodChannel(RocConstants.methodChannelNativeSpeech);

  static Uint8List? _cachedSplashWav;
  static Uint8List? _cachedCompleteWav;

  static bool get _isTestEnvironment {
    if (kIsWeb) return true;
    final bindingName = ServicesBinding.instance.runtimeType.toString();
    return bindingName.contains('Test');
  }

  /// Synthesizes the signature warm ascending D-major-ninth 3-note harmonic bell
  /// (`D5 587.33 Hz -> F#5 739.99 Hz -> A5 880.00 Hz`, `320 ms`) as a valid RIFF WAV.
  static Uint8List synthesizeWarmSplashChimeWav({int sampleRate = 44100}) {
    final cached = _cachedSplashWav;
    if (cached != null && sampleRate == 44100) return cached;

    const durationSec = 0.32;
    final numSamples = (sampleRate * durationSec).round();
    final samples = Float64List(numSamples);

    const notes = <(double, double, double)>[
      // (startTimeSec, frequencyHz, gain)
      (0.000, 587.33, 0.22), // D5
      (0.065, 739.99, 0.20), // F#5
      (0.130, 880.00, 0.24), // A5
    ];

    for (var i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      var v = 0.0;
      for (final (onset, freq, gain) in notes) {
        if (t < onset) continue;
        final dt = t - onset;
        // Soft 10ms raised-cosine attack to eliminate clicks + warm bell decay
        final attack = dt < 0.010 ? 0.5 * (1.0 - cos(pi * dt / 0.010)) : 1.0;
        final decay = exp(-dt * 10.5);
        final fundamental = sin(2.0 * pi * freq * dt);
        final warmOvertone = 0.16 * sin(2.0 * pi * (freq * 2.0) * dt);
        v += gain * attack * decay * (fundamental + warmOvertone);
      }
      samples[i] = v.clamp(-0.85, 0.85);
    }

    final wav = _encodeMonoPcm16Wav(samples, sampleRate: sampleRate);
    if (sampleRate == 44100) _cachedSplashWav = wav;
    return wav;
  }

  /// Synthesizes a subtle `140 ms` warm two-tone completion earcon (`A5 -> D6`).
  static Uint8List synthesizeSoftCompleteEarconWav({int sampleRate = 44100}) {
    final cached = _cachedCompleteWav;
    if (cached != null && sampleRate == 44100) return cached;

    const durationSec = 0.15;
    final numSamples = (sampleRate * durationSec).round();
    final samples = Float64List(numSamples);

    const notes = <(double, double, double)>[
      (0.000, 880.00, 0.16),
      (0.045, 1174.66, 0.15),
    ];

    for (var i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      var v = 0.0;
      for (final (onset, freq, gain) in notes) {
        if (t < onset) continue;
        final dt = t - onset;
        final attack = dt < 0.008 ? 0.5 * (1.0 - cos(pi * dt / 0.008)) : 1.0;
        final decay = exp(-dt * 18.0);
        v += gain * attack * decay * sin(2.0 * pi * freq * dt);
      }
      samples[i] = v.clamp(-0.80, 0.80);
    }

    final wav = _encodeMonoPcm16Wav(samples, sampleRate: sampleRate);
    if (sampleRate == 44100) _cachedCompleteWav = wav;
    return wav;
  }

  /// Plays the subtle warm splash reveal chime on device startup.
  static Future<void> playSplashRevealChime() async {
    if (_isTestEnvironment) return;
    try {
      final wav = synthesizeWarmSplashChimeWav();
      await _channel.invokeMethod<bool>('playEarconWav', wav);
    } catch (_) {
      // Safe fallback on platforms without earcon handler
    }
  }

  /// Plays a subtle tactile completion chime when setup or AI generation finishes.
  static Future<void> playSoftCompletionCue() async {
    if (_isTestEnvironment) return;
    try {
      final wav = synthesizeSoftCompleteEarconWav();
      await _channel.invokeMethod<bool>('playEarconWav', wav);
    } catch (_) {}
  }

  static Uint8List _encodeMonoPcm16Wav(
    Float64List samples, {
    required int sampleRate,
  }) {
    final dataBytes = samples.length * 2;
    final totalBytes = 44 + dataBytes;
    final buffer = ByteData(totalBytes);

    // "RIFF" chunk descriptor
    buffer
      ..setUint8(0, 0x52) // R
      ..setUint8(1, 0x49) // I
      ..setUint8(2, 0x46) // F
      ..setUint8(3, 0x46) // F
      ..setUint32(4, 36 + dataBytes, Endian.little)
      ..setUint8(8, 0x57) // W
      ..setUint8(9, 0x41) // A
      ..setUint8(10, 0x56) // V
      ..setUint8(11, 0x45) // E
      // "fmt " sub-chunk
      ..setUint8(12, 0x66) // f
      ..setUint8(13, 0x6D) // m
      ..setUint8(14, 0x74) // t
      ..setUint8(15, 0x20) // ' '
      ..setUint32(16, 16, Endian.little) // PCM header size
      ..setUint16(20, 1, Endian.little) // AudioFormat = 1 (PCM)
      ..setUint16(22, 1, Endian.little) // NumChannels = 1 (Mono)
      ..setUint32(24, sampleRate, Endian.little)
      ..setUint32(28, sampleRate * 2, Endian.little) // ByteRate
      ..setUint16(32, 2, Endian.little) // BlockAlign
      ..setUint16(34, 16, Endian.little) // BitsPerSample
      // "data" sub-chunk
      ..setUint8(36, 0x64) // d
      ..setUint8(37, 0x61) // a
      ..setUint8(38, 0x74) // t
      ..setUint8(39, 0x61) // a
      ..setUint32(40, dataBytes, Endian.little);

    for (var i = 0; i < samples.length; i++) {
      final pcm16 = (samples[i] * 32767.0).round().clamp(-32768, 32767);
      buffer.setInt16(44 + (i * 2), pcm16, Endian.little);
    }
    return buffer.buffer.asUint8List();
  }
}
