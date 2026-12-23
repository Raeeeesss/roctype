import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/security/privacy_guard.dart';
import 'package:roc_type/features/memory_engine/memory_models.dart';

part 'gec_models.freezed.dart';

enum SlmBackendUsed {
  appleFoundationModels('Apple FoundationModels (On-Device)'),
  liteRtGpu('LiteRT-LM GPU'),
  liteRtNpu('LiteRT-LM NPU'),
  liteRtCpu('LiteRT-LM CPU'),
  deterministicTier0('ROC Deterministic SGEC Engine');

  const SlmBackendUsed(this.label);
  final String label;
}

@freezed
abstract class PolishRequest with _$PolishRequest {
  const factory PolishRequest({
    required String rawSpokenText,
    @Default(RocTone.executive) RocTone requestedTone,
    String? hostAppPackage,
    @Default(EnglishVariant.enIn) EnglishVariant englishVariant,
    @Default(true) bool allowSlm,
    @Default(false) bool useAppMemoryToneIfUnset,
    @Default(PrivacyDecision.standardAllowed) PrivacyDecision privacy,
  }) = _PolishRequest;
}

@freezed
abstract class PolishResult with _$PolishResult {
  const factory PolishResult({
    required String rawSpokenText,
    required String preCleanedText,
    required String polishedText,
    required RocTone appliedTone,
    required MemoryContext memoryContext,
    required SlmBackendUsed backendUsed,
    required int latencyMs,
    @Default(false) bool wasChatbotGuardTriggered,
    String? historyRecordId,
  }) = _PolishResult;
}
