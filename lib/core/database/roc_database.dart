import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/database/tables.dart';
import 'package:roc_type/core/security/privacy_guard.dart';
import 'package:roc_type/core/security/roc_database_key_manager.dart';
import 'package:roc_type/features/memory_engine/phonetic_encoder.dart';
import 'package:uuid/uuid.dart';

part 'roc_database.g.dart';

@DriftDatabase(
  tables: <Type>[
    MemoryVocabulary,
    MemoryCorrectionPatterns,
    MemoryAppStyles,
    MemorySnippets,
    DictationHistory,
  ],
)
class RocDatabase extends _$RocDatabase {
  RocDatabase(super.e);

  factory RocDatabase.encryptedOnDisk({
    required RocDatabaseKeyManager keyManager,
    Directory? overrideDirectory,
    String fileName = 'roc_type_memory_wal.enc.sqlite',
  }) {
    return RocDatabase(
      LazyDatabase(() async {
        final baseDir =
            overrideDirectory ?? await getApplicationDocumentsDirectory();
        await baseDir.create(recursive: true);
        final file = File(p.join(baseDir.path, fileName));
        final hexKey = await keyManager.getOrCreate256BitHexKey();

        return NativeDatabase.createInBackground(
          file,
          setup: (rawDb) {
            rawDb.execute("PRAGMA cipher = 'sqlcipher';");
            rawDb.execute("PRAGMA key = '$hexKey';");
            rawDb.execute('PRAGMA journal_mode = WAL;');
            rawDb.execute('PRAGMA synchronous = NORMAL;');
            rawDb.execute('PRAGMA busy_timeout = 5000;');
            rawDb.execute('PRAGMA foreign_keys = ON;');
          },
        );
      }),
    );
  }

  factory RocDatabase.inMemoryForTest() {
    return RocDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute('PRAGMA foreign_keys = ON;');
        },
      ),
    );
  }

  static const Uuid _uuid = Uuid();

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_vocab_metaphone '
            'ON memory_vocabulary(metaphone_key);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_history_created '
            'ON dictation_history(created_at_ms DESC);',
          );
          await _seedDefaultAppStyles();
        },
      );

  Future<void> _seedDefaultAppStyles() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final defaults = <MemoryAppStylesCompanion>[
      MemoryAppStylesCompanion.insert(
        hostPackageId: 'DEFAULT',
        displayAppName: 'Default Studio & Apps',
        preferredTone: const Value('EXECUTIVE'),
        englishVariant: const Value('EN_IN'),
        customStyleNote: const Value(
          'Clear, modern international executive English.',
        ),
        updatedAtMs: now,
      ),
      MemoryAppStylesCompanion.insert(
        hostPackageId: 'com.whatsapp',
        displayAppName: 'WhatsApp',
        preferredTone: const Value('WARM'),
        englishVariant: const Value('EN_IN'),
        customStyleNote: const Value(
          'Warm, natural, friendly yet professional messaging.',
        ),
        updatedAtMs: now,
      ),
      MemoryAppStylesCompanion.insert(
        hostPackageId: 'com.google.android.gm',
        displayAppName: 'Gmail',
        preferredTone: const Value('EXECUTIVE'),
        englishVariant: const Value('EN_IN'),
        customStyleNote: const Value(
          'Structured, crisp, polite executive email prose.',
        ),
        updatedAtMs: now,
      ),
      MemoryAppStylesCompanion.insert(
        hostPackageId: 'com.Slack',
        displayAppName: 'Slack',
        preferredTone: const Value('CONCISE'),
        englishVariant: const Value('EN_IN'),
        customStyleNote: const Value(
          'Direct, concise team communication without fluff.',
        ),
        updatedAtMs: now,
      ),
      MemoryAppStylesCompanion.insert(
        hostPackageId: 'com.linkedin.android',
        displayAppName: 'LinkedIn',
        preferredTone: const Value('EXECUTIVE'),
        englishVariant: const Value('EN_IN'),
        customStyleNote: const Value(
          'Thoughtful, executive professional networking tone.',
        ),
        updatedAtMs: now,
      ),
    ];

    await batch((b) {
      b.insertAll(memoryAppStyles, defaults, mode: InsertMode.insertOrIgnore);
    });
  }

  // ---------------------------------------------------------------------------
  // Layer 1: Personal Vocabulary & Phonetic Biasing CRUD
  // ---------------------------------------------------------------------------
  Future<List<MemoryVocabularyEntry>> getAllVocabulary() {
    return (select(memoryVocabulary)
          ..orderBy(<OrderingTerm Function($MemoryVocabularyTable)>[
            (t) => OrderingTerm.desc(t.isPinned),
            (t) => OrderingTerm.desc(t.usageCount),
            (t) => OrderingTerm.desc(t.updatedAtMs),
          ]))
        .get();
  }

  Stream<List<MemoryVocabularyEntry>> watchAllVocabulary() {
    return (select(memoryVocabulary)
          ..orderBy(<OrderingTerm Function($MemoryVocabularyTable)>[
            (t) => OrderingTerm.desc(t.isPinned),
            (t) => OrderingTerm.desc(t.usageCount),
            (t) => OrderingTerm.desc(t.updatedAtMs),
          ]))
        .watch();
  }

  Future<String> upsertVocabularyTerm({
    String? id,
    required String canonicalTerm,
    VocabCategory category = VocabCategory.custom,
    List<String> phoneticCues = const <String>[],
    bool isPinned = false,
    PrivacyDecision privacy = PrivacyDecision.standardAllowed,
  }) async {
    if (!privacy.allowMemoryLearning) return '';
    final cleanTerm = canonicalTerm.trim();
    if (cleanTerm.isEmpty) return '';

    final now = DateTime.now().millisecondsSinceEpoch;
    final normalizedCues = phoneticCues
        .map((c) => c.trim().toLowerCase())
        .where((c) => c.isNotEmpty && c != cleanTerm.toLowerCase())
        .toSet()
        .toList();

    final existing = await (select(memoryVocabulary)
          ..where((t) => t.canonicalTerm.lower().equals(cleanTerm.toLowerCase())))
        .getSingleOrNull();

    final metaphone = PhoneticEncoder.encodePhrase(cleanTerm);

    if (existing != null) {
      final mergedCues = <String>{
        ...decodePhoneticCues(existing.phoneticCuesJson),
        ...normalizedCues,
      }.toList();

      await (update(memoryVocabulary)..where((t) => t.id.equals(existing.id)))
          .write(
        MemoryVocabularyCompanion(
          canonicalTerm: Value(cleanTerm),
          category: Value(category.dbValue),
          phoneticCuesJson: Value(jsonEncode(mergedCues)),
          metaphoneKey: Value(metaphone),
          usageCount: Value(existing.usageCount + 1),
          isPinned: Value(isPinned ? 1 : existing.isPinned),
          updatedAtMs: Value(now),
        ),
      );
      return existing.id;
    }

    final recordId = id ?? _uuid.v4();
    await into(memoryVocabulary).insert(
      MemoryVocabularyCompanion.insert(
        id: recordId,
        canonicalTerm: cleanTerm,
        category: Value(category.dbValue),
        phoneticCuesJson: Value(jsonEncode(normalizedCues)),
        metaphoneKey: metaphone,
        usageCount: const Value(1),
        isPinned: Value(isPinned ? 1 : 0),
        updatedAtMs: now,
      ),
      mode: InsertMode.insertOrReplace,
    );
    return recordId;
  }

  Future<void> deleteVocabularyTerm(String id) async {
    await (delete(memoryVocabulary)..where((t) => t.id.equals(id))).go();
  }

  static List<String> decodePhoneticCues(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is List<dynamic>) {
        return decoded.map((e) => e.toString().trim()).where((s) => s.isNotEmpty).toList();
      }
    } catch (_) {
      // Fallback to empty cues if malformed
    }
    return const <String>[];
  }

  // ---------------------------------------------------------------------------
  // Layer 2: L2 Recurring Pattern & Correction Memory CRUD
  // ---------------------------------------------------------------------------
  Future<List<MemoryCorrectionPatternEntry>> getActiveCorrectionPatterns() {
    return (select(memoryCorrectionPatterns)
          ..where((t) => t.isEnabled.equals(1))
          ..orderBy(<OrderingTerm Function($MemoryCorrectionPatternsTable)>[
            (t) => OrderingTerm.desc(t.confidence),
            (t) => OrderingTerm.desc(t.occurrenceCount),
          ]))
        .get();
  }

  Stream<List<MemoryCorrectionPatternEntry>> watchAllCorrectionPatterns() {
    return (select(memoryCorrectionPatterns)
          ..orderBy(<OrderingTerm Function($MemoryCorrectionPatternsTable)>[
            (t) => OrderingTerm.desc(t.occurrenceCount),
            (t) => OrderingTerm.desc(t.updatedAtMs),
          ]))
        .watch();
  }

  Future<void> upsertCorrectionPattern({
    required String spokenPattern,
    required String preferredReplacement,
    double confidence = 0.85,
    PrivacyDecision privacy = PrivacyDecision.standardAllowed,
  }) async {
    if (!privacy.allowMemoryLearning) return;
    final cleanSpoken = spokenPattern.trim().toLowerCase();
    final cleanReplacement = preferredReplacement.trim();
    if (cleanSpoken.isEmpty || cleanReplacement.isEmpty) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    final existing = await (select(memoryCorrectionPatterns)
          ..where((t) => t.spokenPattern.equals(cleanSpoken)))
        .getSingleOrNull();

    if (existing != null) {
      final nextCount = existing.occurrenceCount + 1;
      final boostedConfidence =
          (existing.confidence + 0.05).clamp(0.5, 0.99);
      await (update(memoryCorrectionPatterns)
            ..where((t) => t.id.equals(existing.id)))
          .write(
        MemoryCorrectionPatternsCompanion(
          preferredReplacement: Value(cleanReplacement),
          occurrenceCount: Value(nextCount),
          confidence: Value(boostedConfidence),
          updatedAtMs: Value(now),
        ),
      );
      return;
    }

    await into(memoryCorrectionPatterns).insert(
      MemoryCorrectionPatternsCompanion.insert(
        id: _uuid.v4(),
        spokenPattern: cleanSpoken,
        preferredReplacement: cleanReplacement,
        confidence: Value(confidence),
        occurrenceCount: const Value(1),
        isEnabled: const Value(1),
        updatedAtMs: now,
      ),
    );
  }

  Future<void> toggleCorrectionPattern(String id, {required bool enabled}) async {
    await (update(memoryCorrectionPatterns)..where((t) => t.id.equals(id)))
        .write(
      MemoryCorrectionPatternsCompanion(
        isEnabled: Value(enabled ? 1 : 0),
        updatedAtMs: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Layer 3: App-Aware Tone & Writing Style CRUD
  // ---------------------------------------------------------------------------
  Future<MemoryAppStyleEntry?> getStyleForApp(String? hostPackageId) async {
    if (hostPackageId != null && hostPackageId.isNotEmpty) {
      final exact = await (select(memoryAppStyles)
            ..where((t) => t.hostPackageId.equals(hostPackageId)))
          .getSingleOrNull();
      if (exact != null) return exact;
    }
    return (select(memoryAppStyles)
          ..where((t) => t.hostPackageId.equals('DEFAULT')))
        .getSingleOrNull();
  }

  Stream<List<MemoryAppStyleEntry>> watchAllAppStyles() {
    return select(memoryAppStyles).watch();
  }

  Future<void> upsertAppStyle({
    required String hostPackageId,
    required String displayAppName,
    required RocTone preferredTone,
    EnglishVariant englishVariant = EnglishVariant.enIn,
    String? customStyleNote,
  }) async {
    await into(memoryAppStyles).insertOnConflictUpdate(
      MemoryAppStylesCompanion.insert(
        hostPackageId: hostPackageId,
        displayAppName: displayAppName,
        preferredTone: Value(preferredTone.dbValue),
        englishVariant: Value(englishVariant.dbValue),
        customStyleNote: Value(customStyleNote),
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Layer 4: Voice Snippets CRUD
  // ---------------------------------------------------------------------------
  Future<List<MemorySnippetEntry>> getAllSnippets() {
    return (select(memorySnippets)
          ..orderBy(<OrderingTerm Function($MemorySnippetsTable)>[
            (t) => OrderingTerm.desc(t.usageCount),
            (t) => OrderingTerm.desc(t.updatedAtMs),
          ]))
        .get();
  }

  Stream<List<MemorySnippetEntry>> watchAllSnippets() {
    return (select(memorySnippets)
          ..orderBy(<OrderingTerm Function($MemorySnippetsTable)>[
            (t) => OrderingTerm.desc(t.usageCount),
            (t) => OrderingTerm.desc(t.updatedAtMs),
          ]))
        .watch();
  }

  Future<String> upsertSnippet({
    String? id,
    required String triggerPhrase,
    required String expansionText,
    PrivacyDecision privacy = PrivacyDecision.standardAllowed,
  }) async {
    if (!privacy.allowMemoryLearning) return '';
    final cleanTrigger = triggerPhrase.trim().toLowerCase();
    final cleanExpansion = expansionText.trim();
    if (cleanTrigger.isEmpty || cleanExpansion.isEmpty) return '';

    final now = DateTime.now().millisecondsSinceEpoch;
    final existing = await (select(memorySnippets)
          ..where((t) => t.triggerPhrase.equals(cleanTrigger)))
        .getSingleOrNull();

    if (existing != null) {
      await (update(memorySnippets)..where((t) => t.id.equals(existing.id)))
          .write(
        MemorySnippetsCompanion(
          expansionText: Value(cleanExpansion),
          updatedAtMs: Value(now),
        ),
      );
      return existing.id;
    }

    final recordId = id ?? _uuid.v4();
    await into(memorySnippets).insert(
      MemorySnippetsCompanion.insert(
        id: recordId,
        triggerPhrase: cleanTrigger,
        expansionText: cleanExpansion,
        usageCount: const Value(0),
        updatedAtMs: now,
      ),
    );
    return recordId;
  }

  Future<void> deleteSnippet(String id) async {
    await (delete(memorySnippets)..where((t) => t.id.equals(id))).go();
  }

  // ---------------------------------------------------------------------------
  // Dictation History CRUD & Privacy Wipe
  // ---------------------------------------------------------------------------
  Future<String?> recordDictation({
    required String rawSpokenText,
    required String polishedText,
    required RocTone toneUsed,
    String sourceLanguage = 'AUTO',
    String targetLanguage = 'en',
    String? hostAppPackage,
    int latencyMs = 0,
    PrivacyDecision privacy = PrivacyDecision.standardAllowed,
  }) async {
    if (!privacy.allowHistoryPersistence) return null;
    final cleanPolished = polishedText.trim();
    if (cleanPolished.isEmpty) return null;

    final id = _uuid.v4();
    final words = cleanPolished
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;

    await into(dictationHistory).insert(
      DictationHistoryCompanion.insert(
        id: id,
        rawSpokenText: rawSpokenText.trim(),
        polishedText: cleanPolished,
        toneUsed: toneUsed.dbValue,
        sourceLanguage: Value(sourceLanguage),
        targetLanguage: Value(targetLanguage),
        hostAppPackage: Value(hostAppPackage),
        wordCount: Value(words),
        latencyMs: Value(latencyMs),
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    return id;
  }

  Future<void> saveUserEditedDictation({
    required String historyId,
    required String userEditedFinal,
    PrivacyDecision privacy = PrivacyDecision.standardAllowed,
  }) async {
    if (!privacy.allowHistoryPersistence) return;
    await (update(dictationHistory)..where((t) => t.id.equals(historyId)))
        .write(
      DictationHistoryCompanion(
        userEditedFinal: Value(userEditedFinal.trim()),
      ),
    );
  }

  Stream<List<DictationHistoryEntry>> watchRecentDictations({int limit = 50}) {
    return (select(dictationHistory)
          ..orderBy(<OrderingTerm Function($DictationHistoryTable)>[
            (t) => OrderingTerm.desc(t.createdAtMs),
          ])
          ..limit(limit))
        .watch();
  }

  Future<int> countTodayDictations() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day).millisecondsSinceEpoch;
    final countExp = dictationHistory.id.count();
    final query = selectOnly(dictationHistory)
      ..addColumns(<Expression<Object>>[countExp])
      ..where(dictationHistory.createdAtMs.isBiggerOrEqualValue(startOfDay));
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  Future<void> deleteHistoryItem(String id) async {
    await (delete(dictationHistory)..where((t) => t.id.equals(id))).go();
  }

  Future<void> wipeAllMemoryAndHistory() async {
    await transaction(() async {
      await delete(memoryVocabulary).go();
      await delete(memoryCorrectionPatterns).go();
      await delete(memorySnippets).go();
      await delete(dictationHistory).go();
      await delete(memoryAppStyles).go();
      await _seedDefaultAppStyles();
    });
  }
}
