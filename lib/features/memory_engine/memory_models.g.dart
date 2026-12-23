// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memory_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MatchedVocabularyCue _$MatchedVocabularyCueFromJson(
  Map<String, dynamic> json,
) => _MatchedVocabularyCue(
  id: json['id'] as String,
  canonicalTerm: json['canonicalTerm'] as String,
  matchedSpokenSpan: json['matchedSpokenSpan'] as String,
  category: $enumDecode(_$VocabCategoryEnumMap, json['category']),
  score: (json['score'] as num).toDouble(),
  isExactCueMatch: json['isExactCueMatch'] as bool? ?? false,
);

Map<String, dynamic> _$MatchedVocabularyCueToJson(
  _MatchedVocabularyCue instance,
) => <String, dynamic>{
  'id': instance.id,
  'canonicalTerm': instance.canonicalTerm,
  'matchedSpokenSpan': instance.matchedSpokenSpan,
  'category': _$VocabCategoryEnumMap[instance.category]!,
  'score': instance.score,
  'isExactCueMatch': instance.isExactCueMatch,
};

const _$VocabCategoryEnumMap = {
  VocabCategory.person: 'person',
  VocabCategory.company: 'company',
  VocabCategory.place: 'place',
  VocabCategory.jargon: 'jargon',
  VocabCategory.custom: 'custom',
};

_TriggeredSnippet _$TriggeredSnippetFromJson(Map<String, dynamic> json) =>
    _TriggeredSnippet(
      id: json['id'] as String,
      triggerPhrase: json['triggerPhrase'] as String,
      matchedSpokenSpan: json['matchedSpokenSpan'] as String,
      expansionText: json['expansionText'] as String,
    );

Map<String, dynamic> _$TriggeredSnippetToJson(_TriggeredSnippet instance) =>
    <String, dynamic>{
      'id': instance.id,
      'triggerPhrase': instance.triggerPhrase,
      'matchedSpokenSpan': instance.matchedSpokenSpan,
      'expansionText': instance.expansionText,
    };

_LearnedPatternRule _$LearnedPatternRuleFromJson(Map<String, dynamic> json) =>
    _LearnedPatternRule(
      spokenPattern: json['spokenPattern'] as String,
      preferredReplacement: json['preferredReplacement'] as String,
      confidence: (json['confidence'] as num).toDouble(),
    );

Map<String, dynamic> _$LearnedPatternRuleToJson(_LearnedPatternRule instance) =>
    <String, dynamic>{
      'spokenPattern': instance.spokenPattern,
      'preferredReplacement': instance.preferredReplacement,
      'confidence': instance.confidence,
    };

_AppStyleProfile _$AppStyleProfileFromJson(Map<String, dynamic> json) =>
    _AppStyleProfile(
      hostPackageId: json['hostPackageId'] as String,
      displayAppName: json['displayAppName'] as String,
      preferredTone: $enumDecode(_$RocToneEnumMap, json['preferredTone']),
      englishVariant: $enumDecode(
        _$EnglishVariantEnumMap,
        json['englishVariant'],
      ),
      customStyleNote: json['customStyleNote'] as String?,
    );

Map<String, dynamic> _$AppStyleProfileToJson(_AppStyleProfile instance) =>
    <String, dynamic>{
      'hostPackageId': instance.hostPackageId,
      'displayAppName': instance.displayAppName,
      'preferredTone': _$RocToneEnumMap[instance.preferredTone]!,
      'englishVariant': _$EnglishVariantEnumMap[instance.englishVariant]!,
      'customStyleNote': instance.customStyleNote,
    };

const _$RocToneEnumMap = {
  RocTone.executive: 'executive',
  RocTone.polite: 'polite',
  RocTone.concise: 'concise',
  RocTone.warm: 'warm',
};

const _$EnglishVariantEnumMap = {
  EnglishVariant.enIn: 'enIn',
  EnglishVariant.enUs: 'enUs',
  EnglishVariant.enGb: 'enGb',
};

_MemoryContext _$MemoryContextFromJson(
  Map<String, dynamic> json,
) => _MemoryContext(
  vocabularyMatches:
      (json['vocabularyMatches'] as List<dynamic>?)
          ?.map((e) => MatchedVocabularyCue.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <MatchedVocabularyCue>[],
  triggeredSnippets:
      (json['triggeredSnippets'] as List<dynamic>?)
          ?.map((e) => TriggeredSnippet.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <TriggeredSnippet>[],
  patternRules:
      (json['patternRules'] as List<dynamic>?)
          ?.map((e) => LearnedPatternRule.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <LearnedPatternRule>[],
  appStyle: json['appStyle'] == null
      ? null
      : AppStyleProfile.fromJson(json['appStyle'] as Map<String, dynamic>),
  estimatedTokens: (json['estimatedTokens'] as num?)?.toInt() ?? 0,
  retrievalLatencyMicros:
      (json['retrievalLatencyMicros'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$MemoryContextToJson(_MemoryContext instance) =>
    <String, dynamic>{
      'vocabularyMatches': instance.vocabularyMatches,
      'triggeredSnippets': instance.triggeredSnippets,
      'patternRules': instance.patternRules,
      'appStyle': instance.appStyle,
      'estimatedTokens': instance.estimatedTokens,
      'retrievalLatencyMicros': instance.retrievalLatencyMicros,
    };
