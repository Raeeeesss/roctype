import 'package:drift/drift.dart';

/// Layer 1: Lexical & Phonetic Biasing Memory (Personal Dictionary)
@DataClassName('MemoryVocabularyEntry')
class MemoryVocabulary extends Table {
  @override
  String get tableName => 'memory_vocabulary';

  TextColumn get id => text()();
  TextColumn get canonicalTerm => text().named('canonical_term')();
  TextColumn get category =>
      text().withDefault(const Constant('CUSTOM'))();
  TextColumn get phoneticCuesJson =>
      text().named('phonetic_cues_json').withDefault(const Constant('[]'))();
  TextColumn get metaphoneKey => text().named('metaphone_key')();
  IntColumn get usageCount =>
      integer().named('usage_count').withDefault(const Constant(1))();
  IntColumn get isPinned =>
      integer().named('is_pinned').withDefault(const Constant(0))();
  IntColumn get updatedAtMs => integer().named('updated_at_ms')();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// Layer 2: L2 Recurring Pattern & Correction Memory (Abstract, Non-Sensitive)
@DataClassName('MemoryCorrectionPatternEntry')
class MemoryCorrectionPatterns extends Table {
  @override
  String get tableName => 'memory_correction_patterns';

  TextColumn get id => text()();
  TextColumn get spokenPattern => text().named('spoken_pattern')();
  TextColumn get preferredReplacement =>
      text().named('preferred_replacement')();
  RealColumn get confidence =>
      real().withDefault(const Constant(0.8))();
  IntColumn get occurrenceCount =>
      integer().named('occurrence_count').withDefault(const Constant(1))();
  IntColumn get isEnabled =>
      integer().named('is_enabled').withDefault(const Constant(1))();
  IntColumn get updatedAtMs => integer().named('updated_at_ms')();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// Layer 3: App-Aware Tone & Writing Style Memory
@DataClassName('MemoryAppStyleEntry')
class MemoryAppStyles extends Table {
  @override
  String get tableName => 'memory_app_styles';

  TextColumn get hostPackageId => text().named('host_package_id')();
  TextColumn get displayAppName => text().named('display_app_name')();
  TextColumn get preferredTone =>
      text().named('preferred_tone').withDefault(const Constant('EXECUTIVE'))();
  TextColumn get englishVariant =>
      text().named('english_variant').withDefault(const Constant('EN_IN'))();
  TextColumn get customStyleNote =>
      text().named('custom_style_note').nullable()();
  IntColumn get updatedAtMs => integer().named('updated_at_ms')();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{hostPackageId};
}

/// Layer 4: Voice Shortcuts / Reusable Snippets Memory
@DataClassName('MemorySnippetEntry')
class MemorySnippets extends Table {
  @override
  String get tableName => 'memory_snippets';

  TextColumn get id => text()();
  TextColumn get triggerPhrase => text().named('trigger_phrase').unique()();
  TextColumn get expansionText => text().named('expansion_text')();
  IntColumn get usageCount =>
      integer().named('usage_count').withDefault(const Constant(0))();
  IntColumn get updatedAtMs => integer().named('updated_at_ms')();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// Editorial Dictation History (Optional, Auto-Prunable, 100% Local)
@DataClassName('DictationHistoryEntry')
class DictationHistory extends Table {
  @override
  String get tableName => 'dictation_history';

  TextColumn get id => text()();
  TextColumn get rawSpokenText => text().named('raw_spoken_text')();
  TextColumn get polishedText => text().named('polished_text')();
  TextColumn get toneUsed => text().named('tone_used')();
  TextColumn get sourceLanguage =>
      text().named('source_language').withDefault(const Constant('AUTO'))();
  TextColumn get targetLanguage =>
      text().named('target_language').withDefault(const Constant('en'))();
  TextColumn get hostAppPackage =>
      text().named('host_app_package').nullable()();
  IntColumn get wordCount =>
      integer().named('word_count').withDefault(const Constant(0))();
  IntColumn get latencyMs =>
      integer().named('latency_ms').withDefault(const Constant(0))();
  TextColumn get userEditedFinal =>
      text().named('user_edited_final').nullable()();
  IntColumn get createdAtMs => integer().named('created_at_ms')();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
