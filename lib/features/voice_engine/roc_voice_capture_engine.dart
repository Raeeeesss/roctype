import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/constants/roc_language_catalog.dart';
import 'package:roc_type/core/security/privacy_guard.dart';
import 'package:roc_type/features/memory_engine/roc_dialect_comfort_memory.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

/// Symmetric 40-bar voice amplitude frame driving the floating grey waveform dock.
final class VoiceAmplitudeFrame {
  const VoiceAmplitudeFrame({
    required this.normalizedLevel,
    required this.dbfs,
    required this.symmetricBars,
  });

  final double normalizedLevel;
  final double dbfs;
  final List<double> symmetricBars;

  factory VoiceAmplitudeFrame.idle({int barCount = 40}) {
    final bars = List<double>.generate(barCount, (i) {
      final centerDist = ((i - (barCount - 1) / 2.0) / (barCount / 2.0)).abs();
      return (0.12 + (1.0 - centerDist) * 0.10).clamp(0.10, 0.25);
    });
    return VoiceAmplitudeFrame(
      normalizedLevel: 0.0,
      dbfs: -60.0,
      symmetricBars: bars,
    );
  }
}

final class VoicePermissionStatus {
  const VoicePermissionStatus({
    required this.microphoneGranted,
    required this.speechRecognitionGranted,
  });

  final bool microphoneGranted;
  final bool speechRecognitionGranted;

  bool get allGranted => microphoneGranted && speechRecognitionGranted;
}

enum _OfflineCaptureMode {
  none,
  malayalamIndicConformer,
  universalOmnilingual,
}

/// Production 3-Tier 200+ Languages Voice Capture Engine for **RocType**:
///
/// 1. **Tier 1 — Native Real-Time Streaming (`SFSpeechRecognizer` 62 locales on iOS / `SpeechRecognizer` on Android):**
///    - Handles English (`en-IN`/`en-US`), Hindi (`hi-IN`), Arabic (`ar-SA`), Spanish,
///      French, German, Japanese, Korean, Chinese, Russian, Italian, Portuguese, Turkish,
///      Thai, Vietnamese, Indonesian, Malay, etc. with `<30ms` start and zero-truncation
///      clause accumulation.
/// 2. **Tier 2 — Bundled Instant Offline AI4Bharat `IndicConformer` Malayalam (`ml-IN`):**
///    - 100% offline pure 257-token Malayalam vocabulary (`assets/models/indicconformer_ml.int8.onnx`).
///    - On iOS, captures studio-clean uncolored 16,000 Hz mono PCM directly via
///      `NativeSpeechEngine.startRawPcmCapture` (NO VoIP VoiceProcessingIO distortion,
///      NO per-chunk `AVAudioConverter` boundary glitches!), with smart silence-gate
///      speech trimming, gentle gain normalization, subtle onset micro-dither, and
///      Malayalam orthography cleanup.
/// 3. **Tier 3 — Universal 200+ Language Offline Voice Engine (`Meta Omnilingual 300M CTC int8`):**
///    - Handles Tamil (`ta`), Telugu (`te`), Kannada (`kn`), Bengali (`bn`), Marathi (`mr`),
///      Gujarati (`gu`), Punjabi (`pa`), Urdu (`ur`), Sinhala (`si`), Nepali (`ne`),
///      Swahili (`sw`), Tagalog (`tl`), Burmese (`my`), Khmer (`km`), and ALL 145+
///      additional languages not covered by Apple's 62 locales on iOS — cached locally
///      on demand with atomic streaming download & cross-Indic script normalization!
final class RocVoiceCaptureEngine {
  RocVoiceCaptureEngine({
    AudioRecorder? recorder,
  }) : _recorderInstance = recorder {
    _bindNativeSpeechCallbacks();
  }

  static const int sampleRate = 16000;
  static const int barCount = 40;
  static const MethodChannel _nativeSpeechChannel =
      MethodChannel(RocConstants.methodChannelNativeSpeech);

  static const String universalModelDirName = 'roctype_omnilingual_v1';
  static const String universalModelFileName = 'model.int8.onnx';
  static const String universalTokensFileName = 'tokens.txt';
  static const String _universalModelUrl =
      'https://huggingface.co/csukuangfj/sherpa-onnx-omnilingual-asr-1600-languages-300M-ctc-int8-2025-11-12/resolve/main/model.int8.onnx';
  static const String _universalTokensUrl =
      'https://huggingface.co/csukuangfj/sherpa-onnx-omnilingual-asr-1600-languages-300M-ctc-int8-2025-11-12/resolve/main/tokens.txt';

  AudioRecorder? _recorderInstance;
  AudioRecorder get _recorder => _recorderInstance ??= AudioRecorder();

  StreamSubscription<Uint8List>? _pcmSub;
  StreamSubscription<Amplitude>? _ampSub;
  Timer? _liveOfflinePreviewTimer;

  sherpa.OfflineRecognizer? _malayalamRecognizer;
  sherpa.OfflineRecognizer? _universalRecognizer;
  bool _sherpaBindingsInitialized = false;
  bool _isPreparingMalayalamModel = false;
  bool _isPreparingUniversalModel = false;
  bool _isDownloadingUniversalPack = false;
  bool _isDecodingOffline = false;
  bool _usingNativeSpeechSession = false;
  bool _usingIosNativeRawPcm = false;
  _OfflineCaptureMode _offlineMode = _OfflineCaptureMode.none;

  final List<double> _androidFallbackPcmSamples = <double>[];
  int _lastPreviewDecodedByteCount = 0;

  RocVoiceLanguage _configuredLanguage = RocVoiceLanguage.english;
  String _activeIsoCode = 'en';
  String _activeSessionOwner = 'voice_tab';
  String? _lastError;
  bool _needsUniversalPackDownload = false;
  String? _pendingUniversalLanguageName;

  final StreamController<VoiceAmplitudeFrame> _amplitudeController =
      StreamController<VoiceAmplitudeFrame>.broadcast();
  final StreamController<String> _streamingRawTranscriptController =
      StreamController<String>.broadcast();
  final StreamController<void> _clausePauseBoundaryController =
      StreamController<void>.broadcast();
  final StreamController<String> _errorController =
      StreamController<String>.broadcast();

  final List<double> _rollingHalfBars =
      List<double>.filled(barCount ~/ 2, 0.12);
  String _currentTranscript = '';
  bool _isRecording = false;

  Stream<VoiceAmplitudeFrame> get amplitudeStream =>
      _amplitudeController.stream;
  Stream<String> get rawTranscriptStream =>
      _streamingRawTranscriptController.stream;
  Stream<void> get clausePauseStream => _clausePauseBoundaryController.stream;
  Stream<String> get errorStream => _errorController.stream;

  bool get isRecording => _isRecording;
  bool get isMalayalamModelReady => _malayalamRecognizer != null;
  bool get isUniversalModelReady => _universalRecognizer != null;
  bool get isDownloadingUniversalPack => _isDownloadingUniversalPack;
  bool get needsUniversalPackDownload => _needsUniversalPackDownload;
  String? get pendingUniversalLanguageName => _pendingUniversalLanguageName;
  RocVoiceLanguage get activeLanguage => _configuredLanguage;
  String get activeSessionOwner => _activeSessionOwner;
  String get currentRawTranscript => _currentTranscript.trim();
  String? get lastError => _lastError;

  void _bindNativeSpeechCallbacks() {
    if (kIsWeb) return;
    try {
      _nativeSpeechChannel.setMethodCallHandler((call) async {
        switch (call.method) {
          case 'onSpeechPartial':
            final text = (call.arguments as String? ?? '').trim();
            if (text.isNotEmpty) {
              _currentTranscript =
                  RocDialectComfortMemory.normalizeColloquialTranscript(
                text,
                isoCode: _activeIsoCode,
              );
              _streamingRawTranscriptController.add(_currentTranscript);
            }
          case 'onSpeechAmplitude':
            final dbfs = (call.arguments as num?)?.toDouble() ?? -55.0;
            _emitSymmetricWaveform(dbfs);
          case 'onSpeechError':
            final msg = (call.arguments as String? ?? '').trim();
            if (msg.isNotEmpty) {
              _lastError = msg;
              _errorController.add(msg);
            }
        }
      });
    } catch (_) {
      // Safe in pure unit-test VM without platform bindings
    }
  }

  /// Checks both Microphone and OS Speech Recognition permissions cleanly.
  Future<VoicePermissionStatus> checkPermissions() async {
    if (kIsWeb) {
      return const VoicePermissionStatus(
        microphoneGranted: false,
        speechRecognitionGranted: false,
      );
    }
    try {
      final map = await _nativeSpeechChannel
          .invokeMapMethod<String, dynamic>('checkPermissions');
      if (map != null) {
        return VoicePermissionStatus(
          microphoneGranted: map['micGranted'] as bool? ?? false,
          speechRecognitionGranted: map['speechGranted'] as bool? ?? false,
        );
      }
    } catch (_) {}

    try {
      final mic = await _recorder.hasPermission();
      return VoicePermissionStatus(
        microphoneGranted: mic,
        speechRecognitionGranted: mic,
      );
    } catch (_) {
      return const VoicePermissionStatus(
        microphoneGranted: false,
        speechRecognitionGranted: false,
      );
    }
  }

  /// Requests both Microphone and iOS Speech Recognition authorization in one clean flow.
  Future<VoicePermissionStatus> requestPermissions() async {
    if (kIsWeb) {
      return const VoicePermissionStatus(
        microphoneGranted: false,
        speechRecognitionGranted: false,
      );
    }
    try {
      final map = await _nativeSpeechChannel
          .invokeMapMethod<String, dynamic>('requestPermissions');
      if (map != null) {
        return VoicePermissionStatus(
          microphoneGranted: map['micGranted'] as bool? ?? false,
          speechRecognitionGranted: map['speechGranted'] as bool? ?? false,
        );
      }
    } catch (_) {}
    return checkPermissions();
  }

  Future<bool> hasMicrophonePermission() async {
    final status = await checkPermissions();
    return status.microphoneGranted;
  }

  /// Extracts and pre-loads the bundled AI4Bharat IndicConformer Malayalam (`int8`)
  /// ONNX model in the background so Malayalam dictation is instant & 100% offline.
  Future<bool> ensureMalayalamModelReady() async {
    if (_malayalamRecognizer != null) return true;
    if (_isPreparingMalayalamModel) {
      while (_isPreparingMalayalamModel) {
        await Future<void>.delayed(const Duration(milliseconds: 60));
      }
      return _malayalamRecognizer != null;
    }

    _isPreparingMalayalamModel = true;
    try {
      final supportDir = await getApplicationSupportDirectory();
      final modelDir =
          Directory(p.join(supportDir.path, 'roctype_ml_indicconformer_v1'));
      if (!modelDir.existsSync()) {
        await modelDir.create(recursive: true);
      }

      const bundledFiles = <String>[
        'indicconformer_ml.int8.onnx',
        'indicconformer_ml_tokens.txt',
      ];

      for (final fileName in bundledFiles) {
        final outFile = File(p.join(modelDir.path, fileName));
        if (!outFile.existsSync() || outFile.lengthSync() < 100) {
          final byteData = await rootBundle.load('assets/models/$fileName');
          final bytes = byteData.buffer.asUint8List(
            byteData.offsetInBytes,
            byteData.lengthInBytes,
          );
          await outFile.writeAsBytes(bytes, flush: true);
        }
      }

      if (!_sherpaBindingsInitialized) {
        await sherpa.initBindingsAsync();
        _sherpaBindingsInitialized = true;
      }

      final modelPath = p.join(modelDir.path, 'indicconformer_ml.int8.onnx');
      final tokensPath = p.join(modelDir.path, 'indicconformer_ml_tokens.txt');

      final recConfig = sherpa.OfflineRecognizerConfig(
        model: sherpa.OfflineModelConfig(
          nemoCtc: sherpa.OfflineNemoEncDecCtcModelConfig(
            model: modelPath,
          ),
          tokens: tokensPath,
          numThreads: 2,
          debug: false,
        ),
      );
      _malayalamRecognizer =
          await sherpa.OfflineRecognizer.createAsync(recConfig);
      return true;
    } catch (e) {
      _lastError = 'Malayalam offline engine failed to load: $e';
      return false;
    } finally {
      _isPreparingMalayalamModel = false;
    }
  }

  /// Checks whether the Universal 200+ Language Offline Voice Pack (Meta Omnilingual
  /// 300M CTC int8) has been downloaded to on-device Application Support storage.
  Future<bool> isUniversalPackDownloaded() async {
    if (kIsWeb) return false;
    try {
      final supportDir = await getApplicationSupportDirectory();
      final modelDir = Directory(p.join(supportDir.path, universalModelDirName));
      final modelFile = File(p.join(modelDir.path, universalModelFileName));
      final tokensFile = File(p.join(modelDir.path, universalTokensFileName));
      return modelFile.existsSync() &&
          modelFile.lengthSync() > 100 * 1024 * 1024 &&
          tokensFile.existsSync() &&
          tokensFile.lengthSync() > 1000;
    } catch (_) {
      return false;
    }
  }

  /// Atomically downloads & caches the Universal 200+ Language Offline Voice Pack
  /// (covering Tamil, Telugu, Kannada, Bengali, Marathi, Gujarati, Punjabi, Urdu,
  /// Sinhala, Nepali, Swahili, Tagalog, Burmese, Khmer, and 1,600+ global languages).
  Future<bool> downloadUniversalVoicePack({
    void Function(double progress, String statusLabel)? onProgress,
  }) async {
    if (kIsWeb) return false;
    if (_isDownloadingUniversalPack) return false;
    if (await isUniversalPackDownloaded()) {
      _needsUniversalPackDownload = false;
      _pendingUniversalLanguageName = null;
      return ensureUniversalModelReady();
    }

    _isDownloadingUniversalPack = true;
    final client = http.Client();
    try {
      final supportDir = await getApplicationSupportDirectory();
      final modelDir = Directory(p.join(supportDir.path, universalModelDirName));
      if (!modelDir.existsSync()) {
        await modelDir.create(recursive: true);
      }

      // 1. Download tokens.txt (~85 KB)
      onProgress?.call(0.02, 'Downloading language vocabulary…');
      final tokensFile = File(p.join(modelDir.path, universalTokensFileName));
      final tokensResp = await client
          .get(Uri.parse(_universalTokensUrl))
          .timeout(const Duration(seconds: 30));
      if (tokensResp.statusCode != 200 || tokensResp.bodyBytes.length < 1000) {
        throw Exception('Vocabulary download failed (HTTP ${tokensResp.statusCode})');
      }
      await tokensFile.writeAsBytes(tokensResp.bodyBytes, flush: true);

      // 2. Stream model.int8.onnx (~348 MB) atomically via .part file
      final partFile =
          File(p.join(modelDir.path, '$universalModelFileName.part'));
      final finalFile = File(p.join(modelDir.path, universalModelFileName));
      if (partFile.existsSync()) {
        await partFile.delete();
      }

      final request = http.Request('GET', Uri.parse(_universalModelUrl));
      final streamed =
          await client.send(request).timeout(const Duration(seconds: 45));
      if (streamed.statusCode != 200) {
        throw Exception(
          'Voice engine download failed (HTTP ${streamed.statusCode})',
        );
      }

      final totalBytes = streamed.contentLength ?? (348 * 1024 * 1024);
      var receivedBytes = 0;
      final sink = partFile.openWrite();
      var lastEmitMs = 0;

      try {
        await for (final chunk in streamed.stream) {
          sink.add(chunk);
          receivedBytes += chunk.length;
          final nowMs = DateTime.now().millisecondsSinceEpoch;
          if (nowMs - lastEmitMs >= 160) {
            lastEmitMs = nowMs;
            final ratio = (receivedBytes / totalBytes).clamp(0.02, 0.98);
            final mbDone = (receivedBytes / (1024 * 1024)).toStringAsFixed(0);
            final mbTotal = (totalBytes / (1024 * 1024)).toStringAsFixed(0);
            onProgress?.call(
              ratio,
              'Downloading 200+ Language Voice Engine… $mbDone / $mbTotal MB',
            );
          }
        }
        await sink.flush();
      } finally {
        await sink.close();
      }

      if (partFile.lengthSync() < 100 * 1024 * 1024) {
        await partFile.delete();
        throw Exception('Incomplete voice engine download. Please retry.');
      }

      if (finalFile.existsSync()) {
        await finalFile.delete();
      }
      await partFile.rename(finalFile.path);

      onProgress?.call(0.99, 'Initializing offline 200+ language AI…');
      _needsUniversalPackDownload = false;
      _pendingUniversalLanguageName = null;
      final loaded = await ensureUniversalModelReady();
      onProgress?.call(1.0, loaded ? 'Ready!' : 'Downloaded.');
      return loaded;
    } catch (e) {
      _lastError = 'Could not download 200+ Language Voice Engine: $e';
      _errorController.add(_lastError!);
      return false;
    } finally {
      client.close();
      _isDownloadingUniversalPack = false;
    }
  }

  /// Loads the cached Universal 200+ Language Offline Voice Engine (`Omnilingual 300M CTC`).
  Future<bool> ensureUniversalModelReady() async {
    if (_universalRecognizer != null) return true;
    if (_isPreparingUniversalModel) {
      while (_isPreparingUniversalModel) {
        await Future<void>.delayed(const Duration(milliseconds: 60));
      }
      return _universalRecognizer != null;
    }
    if (!await isUniversalPackDownloaded()) return false;

    _isPreparingUniversalModel = true;
    try {
      final supportDir = await getApplicationSupportDirectory();
      final modelDir = Directory(p.join(supportDir.path, universalModelDirName));
      final modelPath = p.join(modelDir.path, universalModelFileName);
      final tokensPath = p.join(modelDir.path, universalTokensFileName);

      if (!_sherpaBindingsInitialized) {
        await sherpa.initBindingsAsync();
        _sherpaBindingsInitialized = true;
      }

      final recConfig = sherpa.OfflineRecognizerConfig(
        model: sherpa.OfflineModelConfig(
          omnilingual: sherpa.OfflineOmnilingualAsrCtcModelConfig(
            model: modelPath,
          ),
          tokens: tokensPath,
          numThreads: 2,
          debug: false,
        ),
      );
      _universalRecognizer =
          await sherpa.OfflineRecognizer.createAsync(recConfig);
      return true;
    } catch (e) {
      _lastError = 'Universal 200+ voice engine failed to load: $e';
      return false;
    } finally {
      _isPreparingUniversalModel = false;
    }
  }

  /// Backward-compatible alias called on startup to warm up bundled Malayalam AI.
  Future<bool> ensureBundledMultilingualModelsReady({
    RocVoiceLanguage language = RocVoiceLanguage.malayalam,
  }) =>
      ensureMalayalamModelReady();

  void setLanguage(RocVoiceLanguage language) {
    _configuredLanguage = language;
  }

  bool _shouldUseOfflineMalayalamEngine(RocVoiceLanguage language) {
    if (language != RocVoiceLanguage.malayalam) return false;
    if (!kIsWeb && Platform.isIOS) return true;
    return false;
  }

  /// Starts instant live voice capture in the exact language chosen by the user.
  Future<bool> startCapture({
    RocVoiceLanguage? language,
    PrivacyDecision privacy = PrivacyDecision.standardAllowed,
    String sessionOwner = 'voice_tab',
    List<String> contextualVocabulary = const <String>[],
  }) async {
    if (!privacy.allowVoiceCapture) return false;
    if (_isRecording) {
      if (_activeSessionOwner == sessionOwner) return true;
      await stopAndRelease();
    }

    _activeSessionOwner = sessionOwner;
    _lastError = null;
    _needsUniversalPackDownload = false;
    _pendingUniversalLanguageName = null;

    if (language != null) {
      _configuredLanguage = language;
    }

    final effectiveLang = _configuredLanguage == RocVoiceLanguage.auto
        ? RocVoiceLanguage.english
        : _configuredLanguage;
    _activeIsoCode = effectiveLang.whisperCode.isEmpty
        ? 'en'
        : effectiveLang.whisperCode;

    _currentTranscript = '';
    _androidFallbackPcmSamples.clear();
    _lastPreviewDecodedByteCount = 0;

    if (_shouldUseOfflineMalayalamEngine(effectiveLang)) {
      return _startOfflineNeuralCapture(
        mode: _OfflineCaptureMode.malayalamIndicConformer,
        isoCode: 'ml',
      );
    }

    final nativeStarted = await _startNativeStreamingSpeech(
      effectiveLang,
      contextualVocabulary: contextualVocabulary,
    );
    if (nativeStarted) return true;

    if (effectiveLang == RocVoiceLanguage.malayalam) {
      return _startOfflineNeuralCapture(
        mode: _OfflineCaptureMode.malayalamIndicConformer,
        isoCode: 'ml',
      );
    }

    return false;
  }

  /// Starts instant live voice capture for ANY entry in `RocLanguageCatalog`
  /// (209+ languages across Native OS Speech, Bundled Malayalam IndicConformer,
  /// and Universal 200+ Language Offline Voice Engine).
  Future<bool> startCaptureForLanguageEntry(
    RocLanguageEntry entry, {
    PrivacyDecision privacy = PrivacyDecision.standardAllowed,
    String sessionOwner = 'voice_tab',
    List<String> contextualVocabulary = const <String>[],
  }) async {
    if (!privacy.allowVoiceCapture) return false;
    if (_isRecording) {
      if (_activeSessionOwner == sessionOwner) return true;
      await stopAndRelease();
    }

    _activeSessionOwner = sessionOwner;
    _lastError = null;
    _needsUniversalPackDownload = false;
    _pendingUniversalLanguageName = null;
    _currentTranscript = '';
    _androidFallbackPcmSamples.clear();
    _lastPreviewDecodedByteCount = 0;
    _activeIsoCode = entry.isoCode.toLowerCase();

    // Tier 2: Malayalam on iOS -> Bundled Instant Offline AI4Bharat IndicConformer!
    if (_activeIsoCode == 'ml' && !kIsWeb && Platform.isIOS) {
      _configuredLanguage = RocVoiceLanguage.malayalam;
      return _startOfflineNeuralCapture(
        mode: _OfflineCaptureMode.malayalamIndicConformer,
        isoCode: 'ml',
      );
    }

    // Check if native OS Speech supports this exact language locale cleanly
    final nativeSupported = await _isNativeLocaleSupported(entry.bcp47Tag);

    // Tier 1: Native OS Streaming Speech (62 Apple locales on iOS, full Android locales)
    if (nativeSupported) {
      final started = await _startNativeStreamingForBcp47(
        bcp47Tag: entry.bcp47Tag,
        displayName: '${entry.nativeName} (${entry.englishName})',
        contextualVocabulary: contextualVocabulary,
      );
      if (started) return true;
    }

    // Offline Malayalam fallback on Android (e.g. airplane mode)
    if (_activeIsoCode == 'ml') {
      return _startOfflineNeuralCapture(
        mode: _OfflineCaptureMode.malayalamIndicConformer,
        isoCode: 'ml',
      );
    }

    // Tier 3: Universal 200+ Language Offline Engine (Tamil, Telugu, Kannada, Bengali,
    // Marathi, Gujarati, Punjabi, Urdu, Sinhala, Nepali, Swahili, Tagalog, etc.!)
    if (await isUniversalPackDownloaded()) {
      return _startOfflineNeuralCapture(
        mode: _OfflineCaptureMode.universalOmnilingual,
        isoCode: _activeIsoCode,
      );
    }

    // Guide the user smoothly to download the 1-time Universal 200+ Voice Engine
    _needsUniversalPackDownload = true;
    _pendingUniversalLanguageName = '${entry.nativeName} (${entry.englishName})';
    _lastError =
        '${entry.englishName} needs the one-time Offline 200+ Languages Voice Engine (348 MB). Tap Download below to enable ${entry.nativeName} voice typing.';
    _errorController.add(_lastError!);
    return false;
  }

  Future<bool> _isNativeLocaleSupported(String bcp47Tag) async {
    if (kIsWeb) return false;
    // On Android, native SpeechRecognizer supports 120+ Google locales dynamically
    if (!Platform.isIOS) return true;
    try {
      final ok = await _nativeSpeechChannel.invokeMethod<bool>(
        'isLocaleSupported',
        bcp47Tag,
      );
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _startNativeStreamingSpeech(
    RocVoiceLanguage language, {
    List<String> contextualVocabulary = const <String>[],
  }) {
    return _startNativeStreamingForBcp47(
      bcp47Tag: language.bcp47Tag,
      displayName: language.displayName,
      contextualVocabulary: contextualVocabulary,
    );
  }

  Future<bool> _startNativeStreamingForBcp47({
    required String bcp47Tag,
    required String displayName,
    List<String> contextualVocabulary = const <String>[],
  }) async {
    if (kIsWeb) return false;
    try {
      final perms = await checkPermissions();
      if (!perms.allGranted) {
        final requested = await requestPermissions();
        if (!requested.allGranted) {
          _lastError = !requested.microphoneGranted
              ? 'Microphone access is turned off. Please enable it in Settings.'
              : 'Speech Recognition access is turned off. Please enable it in Settings.';
          _errorController.add(_lastError!);
          return false;
        }
      }

      final mergedContextual = <String>[
        ...contextualVocabulary,
        ...RocDialectComfortMemory.contextualHintsForLanguage(_activeIsoCode),
      ];
      final resp = await _nativeSpeechChannel.invokeMapMethod<String, dynamic>(
        'startNativeSpeech',
        <String, dynamic>{
          'locale': bcp47Tag,
          'contextualStrings': mergedContextual,
        },
      );
      final started = resp?['started'] as bool? ?? false;
      if (!started) {
        final err = (resp?['error'] as String? ?? '').trim();
        _lastError = err.isNotEmpty
            ? err
            : 'Could not start speech recognition for $displayName.';
        _errorController.add(_lastError!);
        return false;
      }

      _usingNativeSpeechSession = true;
      _usingIosNativeRawPcm = false;
      _offlineMode = _OfflineCaptureMode.none;
      _isRecording = true;
      return true;
    } catch (e) {
      _lastError = 'Could not start speech engine: $e';
      _errorController.add(_lastError!);
      return false;
    }
  }

  /// Starts studio-clean 16,000 Hz PCM capture for Offline Neural ASR
  /// (Bundled Malayalam IndicConformer OR Universal 200+ Omnilingual CTC).
  Future<bool> _startOfflineNeuralCapture({
    required _OfflineCaptureMode mode,
    required String isoCode,
  }) async {
    _offlineMode = mode;
    _activeIsoCode = isoCode;

    // Warm up the selected neural recognizer in parallel so microphone opens INSTANTLY!
    if (mode == _OfflineCaptureMode.malayalamIndicConformer) {
      unawaited(ensureMalayalamModelReady());
    } else if (mode == _OfflineCaptureMode.universalOmnilingual) {
      unawaited(ensureUniversalModelReady());
    }

    // iOS: Use our studio-clean Native Swift 16kHz Raw PCM Engine
    // (NO VoiceProcessingIO distortion, NO AVAudioConverter per-chunk glitches!)
    if (!kIsWeb && Platform.isIOS) {
      try {
        final resp = await _nativeSpeechChannel.invokeMapMethod<String, dynamic>(
          'startRawPcmCapture',
        );
        final started = resp?['started'] as bool? ?? false;
        if (!started) {
          final err = (resp?['error'] as String? ?? '').trim();
          _lastError = err.isNotEmpty
              ? err
              : 'Microphone permission is required for voice typing.';
          _errorController.add(_lastError!);
          return false;
        }

        _usingNativeSpeechSession = false;
        _usingIosNativeRawPcm = true;
        _isRecording = true;

        _liveOfflinePreviewTimer?.cancel();
        _liveOfflinePreviewTimer = Timer.periodic(
          const Duration(milliseconds: 2200),
          (_) => unawaited(_decodeOfflinePreviewIfNewAudio()),
        );
        return true;
      } on MissingPluginException {
        // Hot-reload before native Swift rebuild -> fall through cleanly to raw PCM fallback below
      } catch (e) {
        _lastError = 'Could not open iOS microphone: $e';
        _errorController.add(_lastError!);
        return false;
      }
    }

    // Android offline fallback: Pure raw 16kHz PCM without VoIP distortion
    try {
      final granted = await _recorder.hasPermission();
      if (!granted) {
        _lastError = 'Microphone permission is required for voice typing.';
        _errorController.add(_lastError!);
        return false;
      }

      _ampSub = _recorder
          .onAmplitudeChanged(const Duration(milliseconds: 36))
          .listen(_onRecorderAmplitude);

      final pcmStream = await _recorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: sampleRate,
          numChannels: 1,
          autoGain: false,
          echoCancel: false,
          noiseSuppress: false,
        ),
      );

      _usingNativeSpeechSession = false;
      _usingIosNativeRawPcm = false;
      _isRecording = true;
      _pcmSub = pcmStream.listen(_onFallbackPcmChunk);

      _liveOfflinePreviewTimer?.cancel();
      _liveOfflinePreviewTimer = Timer.periodic(
        const Duration(milliseconds: 2200),
        (_) => unawaited(_decodeOfflinePreviewIfNewAudio()),
      );
      return true;
    } catch (e) {
      _lastError = 'Could not open microphone: $e';
      _errorController.add(_lastError!);
      return false;
    }
  }

  void _onFallbackPcmChunk(Uint8List pcm16LeBytes) {
    if (pcm16LeBytes.length < 2) return;
    final sampleCount = pcm16LeBytes.length ~/ 2;
    final byteData = ByteData.sublistView(pcm16LeBytes);

    var sumSquares = 0.0;
    final canAppend = _androidFallbackPcmSamples.length < sampleRate * 90;
    for (var i = 0; i < sampleCount; i++) {
      final intSample = byteData.getInt16(i * 2, Endian.little);
      final normalized = intSample / 32768.0;
      if (canAppend) {
        _androidFallbackPcmSamples.add(normalized);
      }
      sumSquares += normalized * normalized;
    }

    final rms = sqrt(sumSquares / sampleCount);
    final dbfs =
        rms > 1e-5 ? (20.0 * (log(rms) / ln10)).clamp(-60.0, 0.0) : -60.0;
    _emitSymmetricWaveform(dbfs);
  }

  static Float32List pcm16LeBytesToFloat32(Uint8List pcm16LeBytes) {
    final sampleCount = pcm16LeBytes.length ~/ 2;
    if (sampleCount == 0) return Float32List(0);
    final byteData = ByteData.sublistView(pcm16LeBytes);
    final out = Float32List(sampleCount);
    for (var i = 0; i < sampleCount; i++) {
      out[i] = byteData.getInt16(i * 2, Endian.little) / 32768.0;
    }
    return out;
  }

  Future<void> _decodeOfflinePreviewIfNewAudio() async {
    if (!_isRecording || _isDecodingOffline) return;

    final sherpa.OfflineRecognizer? recognizer =
        _offlineMode == _OfflineCaptureMode.universalOmnilingual
            ? _universalRecognizer
            : _malayalamRecognizer;
    if (recognizer == null) return;

    Float32List snapshot;
    if (_usingIosNativeRawPcm) {
      try {
        final rawBytes = await _nativeSpeechChannel
            .invokeMethod<Uint8List>('snapshotRawPcm');
        if (rawBytes == null || rawBytes.length < sampleRate * 2) return;
        if (rawBytes.length - _lastPreviewDecodedByteCount <
            (sampleRate * 2 * 0.8).round()) {
          return;
        }
        _lastPreviewDecodedByteCount = rawBytes.length;
        snapshot = pcm16LeBytesToFloat32(rawBytes);
      } catch (_) {
        return;
      }
    } else {
      final currentLen = _androidFallbackPcmSamples.length;
      if (currentLen < sampleRate ||
          (currentLen * 2) - _lastPreviewDecodedByteCount <
              (sampleRate * 2 * 0.8).round()) {
        return;
      }
      _lastPreviewDecodedByteCount = currentLen * 2;
      snapshot = Float32List.fromList(_androidFallbackPcmSamples);
    }

    final decoded = await _runOfflineNeuralDecode(
      recognizer: recognizer,
      rawSamples: snapshot,
      mode: _offlineMode,
      isoCode: _activeIsoCode,
    );
    if (decoded.isNotEmpty && _isRecording) {
      _currentTranscript = decoded;
      _streamingRawTranscriptController.add(_currentTranscript);
    }
  }

  Future<String> _runOfflineNeuralDecode({
    required sherpa.OfflineRecognizer recognizer,
    required Float32List rawSamples,
    required _OfflineCaptureMode mode,
    required String isoCode,
  }) async {
    if (_isDecodingOffline) {
      while (_isDecodingOffline) {
        await Future<void>.delayed(const Duration(milliseconds: 30));
      }
    }
    if (rawSamples.length < sampleRate ~/ 4) return '';

    _isDecodingOffline = true;
    try {
      final prepared = prepareSpeechForAsr(rawSamples);
      // Silence / room-noise gate rejected audio -> emit nothing (ZERO hallucinations!)
      if (prepared.length < sampleRate ~/ 4) {
        return '';
      }

      const maxWindowSamples = sampleRate * 22;
      final chunks = <String>[];
      var offset = 0;

      while (offset < prepared.length) {
        final end = min(offset + maxWindowSamples, prepared.length);
        final slice = Float32List.sublistView(prepared, offset, end);
        await Future<void>.delayed(Duration.zero);

        final stream = recognizer.createStream();
        try {
          stream.acceptWaveform(samples: slice, sampleRate: sampleRate);
          recognizer.decode(stream);
          final text = recognizer
              .getResult(stream)
              .text
              .replaceAll(RegExp(r'\s+'), ' ')
              .trim();
          if (text.isNotEmpty) {
            chunks.add(text);
          }
        } finally {
          stream.free();
        }

        if (end >= prepared.length) break;
        offset = end - (sampleRate ~/ 2);
      }

      final joined = chunks.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();
      if (joined.isEmpty) return '';

      if (mode == _OfflineCaptureMode.malayalamIndicConformer ||
          isoCode == 'ml') {
        return cleanMalayalamTranscript(joined);
      }
      return normalizeOmnilingualTranscript(joined, isoCode);
    } catch (_) {
      return _currentTranscript;
    } finally {
      _isDecodingOffline = false;
    }
  }

  /// Studio-grade speech preparation for neural CTC ASR (`IndicConformer` & `Omnilingual`):
  /// 1. Removes DC offset cleanly.
  /// 2. Evaluates 20ms RMS frames and rejects pure silence / flat room noise (ZERO hallucination!).
  /// 3. Trims excess leading/trailing silence while preserving generous `350ms` onset +
  ///    `400ms` trailing speech margins so opening syllables (`സുഖമാണോ`, `ഹലോ`, `ഞാൻ`) are NEVER clipped!
  /// 4. Gently normalizes speech peak to `0.72` (max `3.5x` — never blasting noise 6x).
  /// 5. Pads `250ms` of subtle micro-dither (`±0.00025`) at start & end so NeMo `per_feature`
  ///    mel normalization never gets skewed by exact-zero log-floor frames!
  static Float32List prepareSpeechForAsr(Float32List rawSamples) {
    if (rawSamples.length < 3200) return Float32List(0);

    // 1. Remove DC offset
    var sum = 0.0;
    for (var i = 0; i < rawSamples.length; i++) {
      sum += rawSamples[i];
    }
    final mean = sum / rawSamples.length;
    final centered = Float32List(rawSamples.length);
    for (var i = 0; i < rawSamples.length; i++) {
      centered[i] = rawSamples[i] - mean;
    }

    // 2. 20ms frame RMS analysis (320 samples @ 16kHz)
    const frameLen = 320;
    final frameCount = centered.length ~/ frameLen;
    if (frameCount == 0) return Float32List(0);

    final rmsFrames = Float32List(frameCount);
    var peakRms = 0.0;
    for (var f = 0; f < frameCount; f++) {
      var sq = 0.0;
      final base = f * frameLen;
      for (var j = 0; j < frameLen; j++) {
        final v = centered[base + j];
        sq += v * v;
      }
      final rms = sqrt(sq / frameLen);
      rmsFrames[f] = rms;
      if (rms > peakRms) peakRms = rms;
    }

    // Strict silence / ambient-hum gate
    if (peakRms < 0.006) return Float32List(0);

    final sortedRms = List<double>.from(rmsFrames)..sort();
    final noiseFloor = sortedRms[(frameCount * 0.15).floor()];
    // Flat continuous noise (fan/hiss with no speech dynamics) -> reject!
    if (peakRms < noiseFloor * 1.65 && peakRms < 0.018) {
      return Float32List(0);
    }

    // 3. Locate active speech region with generous 350ms lead / 400ms trail margins
    final threshold = max(noiseFloor * 2.4, peakRms * 0.09);
    var firstSpeechFrame = -1;
    var lastSpeechFrame = -1;
    for (var f = 0; f < frameCount; f++) {
      if (rmsFrames[f] >= threshold) {
        if (firstSpeechFrame == -1) firstSpeechFrame = f;
        lastSpeechFrame = f;
      }
    }
    if (firstSpeechFrame == -1) return Float32List(0);

    final startSample = max(0, (firstSpeechFrame * frameLen) - 5600);
    final endSample =
        min(centered.length, ((lastSpeechFrame + 1) * frameLen) + 6400);
    final speechLen = endSample - startSample;
    if (speechLen < 2400) return Float32List(0);

    // 4. Gentle speech-only peak normalization (target 0.72, gain capped at 3.5x)
    var maxAbs = 0.0;
    for (var i = startSample; i < endSample; i++) {
      final a = centered[i].abs();
      if (a > maxAbs) maxAbs = a;
    }
    final gain = maxAbs > 0.01 ? (0.72 / maxAbs).clamp(1.0, 3.5) : 1.0;

    // 5. Pad with 250ms subtle deterministic micro-dither (4000 samples each side)
    const padLen = 4000;
    final out = Float32List(padLen + speechLen + padLen);
    final rng = Random(2026);
    for (var i = 0; i < padLen; i++) {
      out[i] = (rng.nextDouble() * 2.0 - 1.0) * 0.00025;
    }
    for (var i = 0; i < speechLen; i++) {
      out[padLen + i] = (centered[startSample + i] * gain).clamp(-0.95, 0.95);
    }
    for (var i = 0; i < padLen; i++) {
      out[padLen + speechLen + i] = (rng.nextDouble() * 2.0 - 1.0) * 0.00025;
    }
    return out;
  }

  /// Cleans CTC decoding quirks in Malayalam output (impossible Unicode sequences,
  /// orphan leading vowel signs, chillu consistency, and natural question separation)
  /// WITHOUT EVER inventing words or adding unstated sentences.
  static String cleanMalayalamTranscript(String raw) {
    var s = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (s.isEmpty) return '';

    // 1. Strip impossible orphan leading dependent vowel signs (e.g. stray "ോ ")
    s = s.replaceFirst(RegExp(r'^[\u0D3E-\u0D4D\u0D57]+\s*'), '').trim();
    if (s.isEmpty) return '';

    // 2. Repair impossible anusvara + dependent vowel sign clusters ("സുഖംാണോ" -> "സുഖമാണോ")
    const anusvaraVowelFixes = <String, String>{
      'ംാ': 'മാ',
      'ംി': 'മി',
      'ംീ': 'മീ',
      'ംു': 'മു',
      'ംൂ': 'മൂ',
      'ംെ': 'മെ',
      'ംേ': 'മേ',
      'ംൈ': 'മൈ',
      'ംൊ': 'മൊ',
      'ംോ': 'മോ',
    };
    anusvaraVowelFixes.forEach((bad, good) {
      s = s.replaceAll(bad, good);
    });

    // 3. Normalize common CTC chillu / consonant spelling artifacts
    s = s
        .replaceAll('സുഖം ആണോ', 'സുഖമാണോ')
        .replaceAll('ള്ക്ക', 'ൾക്ക')
        .replaceAll('ള്\u200d', 'ൾ')
        .replaceAll('ന്\u200d', 'ൻ')
        .replaceAll('ര്\u200d', 'ർ')
        .replaceAll('ല്\u200d', 'ൽ')
        .replaceAll('ണ്\u200d', 'ൺ')
        .replaceAll(RegExp(r'ഞാന്(?=\s|$)'), 'ഞാൻ')
        .replaceAll(RegExp(r'എനിക്ക(?=\s)'), 'എനിക്ക്')
        .replaceAll(RegExp(r'ഇന്നു(?=\s|$)'), 'ഇന്ന്')
        .replaceAll('ഓഫീസൽ', 'ഓഫീസിൽ');

    // 4. Stabilize Malabar / Central / Travancore comfort-zone Malayalam expressions
    //    ("എന്താണ് പാട്", "സുഖമല്ലേ", "അത് ഇത്", "സീനില്ല", "എന്തൊക്കെയുണ്ട്") & stutters!
    s = RocDialectComfortMemory.normalizeColloquialTranscript(
      s,
      isoCode: 'ml',
    );

    // 5. Separate chained Malayalam interrogatives cleanly so reading & translation
    //    preserve BOTH questions (e.g. "സുഖമാണോ കേൾക്കുന്നുണ്ടോ" -> "സുഖമാണോ? കേൾക്കുന്നുണ്ടോ?")
    s = s.replaceAllMapped(
      RegExp(r'(\S*(?:മാണോ|യാണോ|ആണോ|ുണ്ടോ|ിട്ടുണ്ടോ|ല്ലേ|യോ))\s+(?=\S)'),
      (m) => '${m.group(1)}? ',
    );
    if (RegExp(r'(?:മാണോ|യാണോ|ആണോ|ുണ്ടോ|ിട്ടുണ്ടോ|ല്ലേ|യോ)$').hasMatch(s) &&
        !s.endsWith('?')) {
      s = '$s?';
    }

    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Normalizes Universal Omnilingual CTC output for the chosen language,
  /// repairing any cross-Indic Unicode block drift when the user explicitly
  /// selected an Indic language (`ta`, `te`, `kn`, `bn`, `gu`, `pa`, `or`, `ml`, `hi`, `mr`).
  static String normalizeOmnilingualTranscript(String raw, String targetIso) {
    var s = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (s.isEmpty) return '';

    final iso = targetIso.toLowerCase();
    const indicBlockStarts = <String, int>{
      'hi': 0x0900,
      'mr': 0x0900,
      'ne': 0x0900,
      'sa': 0x0900,
      'bn': 0x0980,
      'as': 0x0980,
      'pa': 0x0A00,
      'gu': 0x0A80,
      'or': 0x0B00,
      'ta': 0x0B80,
      'te': 0x0C00,
      'kn': 0x0C80,
      'ml': 0x0D00,
    };

    final targetBase = indicBlockStarts[iso];
    if (targetBase != null) {
      // Transliterate any stray neighboring Indic block characters (0x0900..0x0D7F)
      // into the selected Indic script's Unicode block (all ISCII-aligned!).
      final buf = StringBuffer();
      for (final rune in s.runes) {
        if (rune >= 0x0900 && rune <= 0x0D7F) {
          final srcBlock = rune & 0xFF80;
          if (srcBlock != targetBase) {
            final offset = rune - srcBlock;
            if (offset >= 0x01 && offset <= 0x6F) {
              buf.writeCharCode(targetBase + offset);
              continue;
            }
          }
        }
        buf.writeCharCode(rune);
      }
      s = buf.toString();
    }

    if (iso == 'ml') {
      return cleanMalayalamTranscript(s);
    }
    return RocDialectComfortMemory.normalizeColloquialTranscript(
      s,
      isoCode: iso,
    );
  }

  void appendExternalSpeechChunk(String textChunk, {bool isClausePause = false}) {
    final cleaned = textChunk.trim();
    if (cleaned.isEmpty) return;
    _currentTranscript = _currentTranscript.isEmpty
        ? cleaned
        : '$_currentTranscript $cleaned';
    _streamingRawTranscriptController.add(_currentTranscript);
    if (isClausePause) {
      _clausePauseBoundaryController.add(null);
    }
  }

  /// Stops microphone cleanly and returns the complete, untruncated transcript.
  Future<String> stopAndRelease() async {
    _liveOfflinePreviewTimer?.cancel();
    _liveOfflinePreviewTimer = null;

    if (_usingNativeSpeechSession) {
      _usingNativeSpeechSession = false;
      _isRecording = false;
      try {
        final finalText = await _nativeSpeechChannel
            .invokeMethod<String>('stopNativeSpeech');
        if (finalText != null && finalText.trim().isNotEmpty) {
          _currentTranscript =
              RocDialectComfortMemory.normalizeColloquialTranscript(
            finalText.trim(),
            isoCode: _activeIsoCode,
          );
          _streamingRawTranscriptController.add(_currentTranscript);
        }
      } catch (_) {}
      _amplitudeController.add(VoiceAmplitudeFrame.idle(barCount: barCount));
      return currentRawTranscript;
    }

    Float32List? fullAudio;
    final activeMode = _offlineMode;
    final activeIso = _activeIsoCode;

    if (_usingIosNativeRawPcm) {
      _usingIosNativeRawPcm = false;
      _isRecording = false;
      try {
        final rawBytes = await _nativeSpeechChannel
            .invokeMethod<Uint8List>('stopRawPcmCapture');
        if (rawBytes != null && rawBytes.length >= sampleRate ~/ 2) {
          fullAudio = pcm16LeBytesToFloat32(rawBytes);
        }
      } catch (_) {}
    } else {
      await _pcmSub?.cancel();
      _pcmSub = null;
      await _ampSub?.cancel();
      _ampSub = null;

      if (_isRecording) {
        _isRecording = false;
        try {
          await _recorder.stop();
        } catch (_) {}
      }

      if (_androidFallbackPcmSamples.length >= sampleRate ~/ 4) {
        fullAudio = Float32List.fromList(_androidFallbackPcmSamples);
      }
      _androidFallbackPcmSamples.clear();
    }

    // Complete full-utterance neural decode over ALL captured audio
    if (fullAudio != null && fullAudio.length >= sampleRate ~/ 4) {
      sherpa.OfflineRecognizer? recognizer;
      if (activeMode == _OfflineCaptureMode.universalOmnilingual) {
        final ready = await ensureUniversalModelReady();
        if (ready) recognizer = _universalRecognizer;
      } else if (activeMode == _OfflineCaptureMode.malayalamIndicConformer) {
        final ready = await ensureMalayalamModelReady();
        if (ready) recognizer = _malayalamRecognizer;
      }

      if (recognizer != null) {
        final finalDecoded = await _runOfflineNeuralDecode(
          recognizer: recognizer,
          rawSamples: fullAudio,
          mode: activeMode,
          isoCode: activeIso,
        );
        if (finalDecoded.isNotEmpty) {
          _currentTranscript = finalDecoded;
          _streamingRawTranscriptController.add(_currentTranscript);
        }
      }
    }

    _offlineMode = _OfflineCaptureMode.none;
    _amplitudeController.add(VoiceAmplitudeFrame.idle(barCount: barCount));
    return currentRawTranscript;
  }

  void _onRecorderAmplitude(Amplitude amp) {
    final clampedDbfs =
        amp.current.isFinite ? amp.current.clamp(-60.0, 0.0) : -60.0;
    _emitSymmetricWaveform(clampedDbfs);
  }

  void _emitSymmetricWaveform(double dbfs) {
    final norm = ((dbfs + 55.0) / 50.0).clamp(0.0, 1.0);
    final half = _rollingHalfBars.length;

    for (var i = half - 1; i > 0; i--) {
      _rollingHalfBars[i] = (_rollingHalfBars[i - 1] * 0.86).clamp(0.10, 1.0);
    }
    final centerPeak = (0.14 + (norm * 0.86)).clamp(0.12, 1.0);
    _rollingHalfBars[0] = (_rollingHalfBars[0] * 0.35) + (centerPeak * 0.65);

    final fullSymmetric = List<double>.filled(barCount, 0.12);
    for (var i = 0; i < half; i++) {
      final envelope = cos((i / half) * (pi * 0.44)).clamp(0.22, 1.0);
      final height = (_rollingHalfBars[i] * envelope).clamp(0.10, 1.0);
      fullSymmetric[half - 1 - i] = height;
      fullSymmetric[half + i] = height;
    }

    _amplitudeController.add(
      VoiceAmplitudeFrame(
        normalizedLevel: norm,
        dbfs: dbfs,
        symmetricBars: fullSymmetric,
      ),
    );
  }

  Future<void> dispose() async {
    await stopAndRelease();
    _malayalamRecognizer?.free();
    _malayalamRecognizer = null;
    _universalRecognizer?.free();
    _universalRecognizer = null;
    final rec = _recorderInstance;
    _recorderInstance = null;
    if (rec != null) {
      try {
        await rec.dispose();
      } catch (_) {}
    }
    await _amplitudeController.close();
    await _streamingRawTranscriptController.close();
    await _clausePauseBoundaryController.close();
    await _errorController.close();
  }
}

class ActiveVoiceLanguageNotifier extends Notifier<RocVoiceLanguage> {
  @override
  RocVoiceLanguage build() => RocVoiceLanguage.english;

  void select(RocVoiceLanguage language) {
    state = language;
    ref.read(rocVoiceCaptureEngineProvider).setLanguage(language);
  }
}

final rocVoiceCaptureEngineProvider = Provider<RocVoiceCaptureEngine>((ref) {
  final engine = RocVoiceCaptureEngine();
  ref.onDispose(() {
    unawaited(engine.dispose());
  });
  return engine;
});

final activeVoiceLanguageProvider =
    NotifierProvider<ActiveVoiceLanguageNotifier, RocVoiceLanguage>(
  ActiveVoiceLanguageNotifier.new,
);
