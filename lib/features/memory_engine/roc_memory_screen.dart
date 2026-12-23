import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/theme/roc_type_colors.dart';
import 'package:roc_type/core/theme/roc_type_typography.dart';
import 'package:roc_type/core/widgets/roc_glass_and_icons.dart';
import 'package:roc_type/features/memory_engine/memory_providers.dart';
import 'package:roc_type/features/studio/widgets/roc_editorial_widgets.dart';

/// Clean, Practical `Personal Dictionary & Shortcuts` Manager for RocType.
/// Lets the user save exact spellings for names/places/brands and quick text
/// shortcuts—100% encrypted on-device with zero clutter.
class RocMemoryScreen extends ConsumerStatefulWidget {
  const RocMemoryScreen({
    super.key,
    this.embeddedInTab = false,
  });

  final bool embeddedInTab;

  @override
  ConsumerState<RocMemoryScreen> createState() => _RocMemoryScreenState();
}

class _RocMemoryScreenState extends ConsumerState<RocMemoryScreen> {
  final TextEditingController _termController = TextEditingController();
  final TextEditingController _cuesController = TextEditingController();

  final TextEditingController _snippetTriggerController =
      TextEditingController();
  final TextEditingController _snippetExpansionController =
      TextEditingController();

  @override
  void dispose() {
    _termController.dispose();
    _cuesController.dispose();
    _snippetTriggerController.dispose();
    _snippetExpansionController.dispose();
    super.dispose();
  }

  Future<void> _addVocabularyItem() async {
    final term = _termController.text.trim();
    if (term.isEmpty) return;

    final cues = _cuesController.text
        .split(',')
        .map((c) => c.trim())
        .where((c) => c.isNotEmpty)
        .toList();

    final db = ref.read(rocDatabaseProvider);
    final retriever = ref.read(rocMemoryRetrieverProvider);
    await db.upsertVocabularyTerm(
      canonicalTerm: term,
      category: VocabCategory.custom,
      phoneticCues: cues,
      isPinned: true,
    );
    await retriever.refreshIndex();

    _termController.clear();
    _cuesController.clear();
    if (mounted) {
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved "$term" to Personal Dictionary'),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  Future<void> _addVoiceSnippet() async {
    final trigger = _snippetTriggerController.text.trim();
    final expansion = _snippetExpansionController.text.trim();
    if (trigger.isEmpty || expansion.isEmpty) return;

    final db = ref.read(rocDatabaseProvider);
    final retriever = ref.read(rocMemoryRetrieverProvider);
    await db.upsertSnippet(
      triggerPhrase: trigger,
      expansionText: expansion,
    );
    await retriever.refreshIndex();

    _snippetTriggerController.clear();
    _snippetExpansionController.clear();
    if (mounted) {
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved shortcut "$trigger"'),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);
    final vocabAsync = ref.watch(vocabularyStreamProvider);
    final snippetsAsync = ref.watch(snippetsStreamProvider);

    return Scaffold(
      backgroundColor: palette.canvas,
      body: RocAmbientCloudBackdrop(
        child: SafeArea(
          bottom: !widget.embeddedInTab,
          child: Column(
            children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 12, 4),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Row(
                  children: <Widget>[
                    if (widget.embeddedInTab) ...<Widget>[
                      const RocTypeMark(size: 26),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          'Personal Dictionary',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: RocTypeTypography.editorialSheetTitle(
                            color: palette.inkPrimary,
                          ).copyWith(fontSize: 21),
                        ),
                      ),
                    ] else ...<Widget>[
                      IconButton(
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/');
                          }
                        },
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 19,
                          color: palette.inkPrimary,
                        ),
                        tooltip: 'Back',
                      ),
                      Expanded(
                        child: Text(
                          'Personal Dictionary',
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: RocTypeTypography.editorialSheetTitle(
                            color: palette.inkPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ],
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: RocTypeColors.statusSageSurface,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '100% On-Device Encrypted • Never Sent to Cloud',
                          textAlign: TextAlign.center,
                          style: RocTypeTypography.uiFooterCaption(
                            color: RocTypeColors.statusSageGreen,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Card 1: Custom Names & Words
                    _DictionarySectionCard(
                      iconKind: RocVectorIconKind.dictionaryVault,
                      title: 'Custom Names & Words',
                      subtitle:
                          'Save names, places, or terms so RocType spells them accurately every time.',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          TextField(
                            controller: _termController,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _addVocabularyItem(),
                            style: RocTypeTypography.uiBodyMuted(
                              color: palette.inkPrimary,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Exact Word or Name (e.g., ERE Business Solutions, Kozhikode)',
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _cuesController,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _addVocabularyItem(),
                            style: RocTypeTypography.uiBodyMuted(
                              color: palette.inkPrimary,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Common Mishearings (optional, comma-separated)',
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: palette.ctaFill,
                              foregroundColor: palette.ctaText,
                            ),
                            onPressed: _addVocabularyItem,
                            child: const Text('Save Word'),
                          ),
                          const SizedBox(height: 12),
                          vocabAsync.when(
                            data: (items) {
                              if (items.isEmpty) {
                                return Text(
                                  'No custom words saved yet.',
                                  style: RocTypeTypography.uiFooterCaption(
                                    color: palette.inkMuted,
                                  ),
                                );
                              }
                              return Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: items
                                    .map(
                                      (v) => InputChip(
                                        label: Text(v.canonicalTerm),
                                        onDeleted: () async {
                                          await ref
                                              .read(rocDatabaseProvider)
                                              .deleteVocabularyTerm(v.id);
                                          await ref
                                              .read(rocMemoryRetrieverProvider)
                                              .refreshIndex();
                                        },
                                      ),
                                    )
                                    .toList(),
                              );
                            },
                            loading: () => const SizedBox.shrink(),
                            error: (_, _) => const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Card 2: Quick Text Shortcuts
                    _DictionarySectionCard(
                      iconKind: RocVectorIconKind.smartSpark,
                      title: 'Voice & Text Shortcuts',
                      subtitle:
                          'Speak a short phrase (e.g., "my address") to insert saved text automatically.',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          TextField(
                            controller: _snippetTriggerController,
                            decoration: const InputDecoration(
                              labelText: 'Spoken Phrase (e.g., my office address)',
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _snippetExpansionController,
                            decoration: const InputDecoration(
                              labelText: 'Text to Insert',
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: palette.ctaFill,
                              foregroundColor: palette.ctaText,
                            ),
                            onPressed: _addVoiceSnippet,
                            child: const Text('Save Shortcut'),
                          ),
                          const SizedBox(height: 12),
                          snippetsAsync.when(
                            data: (snippets) {
                              if (snippets.isEmpty) {
                                return Text(
                                  'No shortcuts added yet.',
                                  style: RocTypeTypography.uiFooterCaption(
                                    color: palette.inkMuted,
                                  ),
                                );
                              }
                              return Material(
                                type: MaterialType.transparency,
                                child: Column(
                                  children: snippets
                                      .map(
                                        (s) => ListTile(
                                          contentPadding: EdgeInsets.zero,
                                          dense: true,
                                          title: Text('"${s.triggerPhrase}"'),
                                          subtitle: Text(s.expansionText),
                                          trailing: IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              size: 18,
                                            ),
                                            onPressed: () async {
                                              await ref
                                                  .read(rocDatabaseProvider)
                                                  .deleteSnippet(s.id);
                                              await ref
                                                  .read(
                                                    rocMemoryRetrieverProvider,
                                                  )
                                                  .refreshIndex();
                                            },
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              );
                            },
                            loading: () => const SizedBox.shrink(),
                            error: (_, _) => const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class _DictionarySectionCard extends StatelessWidget {
  const _DictionarySectionCard({
    required this.iconKind,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final RocVectorIconKind iconKind;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);
    return Material(
      color: Colors.transparent,
      child: RocGlassContainer(
        borderRadius: 22,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                RocVectorIconBadge(kind: iconKind, size: 32),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: RocTypeTypography.uiCardTitle(
                      color: palette.inkPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              style: RocTypeTypography.uiBodyMuted(color: palette.inkSecondary),
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}
