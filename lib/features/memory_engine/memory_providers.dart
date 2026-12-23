import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roc_type/core/database/roc_database.dart';
import 'package:roc_type/core/security/privacy_guard.dart';
import 'package:roc_type/core/security/roc_database_key_manager.dart';
import 'package:roc_type/features/memory_engine/passive_memory_learner.dart';
import 'package:roc_type/features/memory_engine/roc_memory_retriever.dart';

final rocDatabaseKeyManagerProvider = Provider<RocDatabaseKeyManager>((ref) {
  return RocDatabaseKeyManager();
});

final rocDatabaseProvider = Provider<RocDatabase>((ref) {
  final keyManager = ref.watch(rocDatabaseKeyManagerProvider);
  final db = RocDatabase.encryptedOnDisk(keyManager: keyManager);
  ref.onDispose(db.close);
  return db;
});

final rocMemoryRetrieverProvider = Provider<RocMemoryRetriever>((ref) {
  final db = ref.watch(rocDatabaseProvider);
  return RocMemoryRetriever(db);
});

final passiveMemoryLearnerProvider = Provider<PassiveMemoryLearner>((ref) {
  final db = ref.watch(rocDatabaseProvider);
  final retriever = ref.watch(rocMemoryRetrieverProvider);
  return PassiveMemoryLearner(database: db, retriever: retriever);
});

class IncognitoDictationNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
  void setIncognito(bool value) => state = value;
}

final incognitoDictationProvider =
    NotifierProvider<IncognitoDictationNotifier, bool>(
  IncognitoDictationNotifier.new,
);

class MemoryLearningPausedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
  void setPaused(bool value) => state = value;
}

final memoryLearningPausedProvider =
    NotifierProvider<MemoryLearningPausedNotifier, bool>(
  MemoryLearningPausedNotifier.new,
);

final activePrivacyDecisionProvider = Provider<PrivacyDecision>((ref) {
  final isIncognito = ref.watch(incognitoDictationProvider);
  final isPaused = ref.watch(memoryLearningPausedProvider);
  return PrivacyGuard.evaluate(
    isIncognitoMode: isIncognito,
    memoryLearningPaused: isPaused,
  );
});

final vocabularyStreamProvider =
    StreamProvider<List<MemoryVocabularyEntry>>((ref) {
  return ref.watch(rocDatabaseProvider).watchAllVocabulary();
});

final snippetsStreamProvider =
    StreamProvider<List<MemorySnippetEntry>>((ref) {
  return ref.watch(rocDatabaseProvider).watchAllSnippets();
});

final appStylesStreamProvider =
    StreamProvider<List<MemoryAppStyleEntry>>((ref) {
  return ref.watch(rocDatabaseProvider).watchAllAppStyles();
});

final correctionPatternsStreamProvider =
    StreamProvider<List<MemoryCorrectionPatternEntry>>((ref) {
  return ref.watch(rocDatabaseProvider).watchAllCorrectionPatterns();
});

final recentDictationsStreamProvider =
    StreamProvider<List<DictationHistoryEntry>>((ref) {
  return ref.watch(rocDatabaseProvider).watchRecentDictations();
});
