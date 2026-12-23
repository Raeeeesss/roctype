import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/theme/roc_type_colors.dart';
import 'package:roc_type/core/theme/roc_type_typography.dart';
import 'package:roc_type/features/keyboard_bridge/roc_share_and_keyboard_service.dart';
import 'package:roc_type/features/memory_engine/memory_providers.dart';

/// Clean Searchable Editorial Archive of Past Polished Dictations (100% Local).
class HistoryArchiveScreen extends ConsumerStatefulWidget {
  const HistoryArchiveScreen({super.key});

  @override
  ConsumerState<HistoryArchiveScreen> createState() =>
      _HistoryArchiveScreenState();
}

class _HistoryArchiveScreenState extends ConsumerState<HistoryArchiveScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);
    final historyAsync = ref.watch(recentDictationsStreamProvider);
    final shareService = ref.watch(rocShareAndKeyboardServiceProvider);

    return Scaffold(
      backgroundColor: palette.canvas,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: <Widget>[
                    IconButton(
                      onPressed: () =>
                          context.canPop() ? context.pop() : context.go('/'),
                      icon: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 19,
                        color: palette.inkPrimary,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Editorial Archive',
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
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: TextField(
                onChanged: (val) => setState(() => _query = val.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Search polished notes...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  filled: true,
                  fillColor: palette.card,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: palette.border, width: 0.8),
                  ),
                ),
              ),
            ),
            Expanded(
              child: historyAsync.when(
                data: (items) {
                  final filtered = _query.isEmpty
                      ? items
                      : items
                          .where(
                            (e) =>
                                e.polishedText.toLowerCase().contains(_query) ||
                                e.rawSpokenText.toLowerCase().contains(_query),
                          )
                          .toList();

                  if (filtered.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No polished dictations stored locally yet.',
                          textAlign: TextAlign.center,
                          style: RocTypeTypography.uiBodyMuted(
                            color: palette.inkSecondary,
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (ctx, idx) {
                      final item = filtered[idx];
                      final text = item.userEditedFinal ?? item.polishedText;
                      final tone = RocTone.fromDb(item.toneUsed);
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: palette.card,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: palette.border, width: 0.8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              text,
                              style: RocTypeTypography.editorialTranscript(
                                color: palette.inkPrimary,
                              ).copyWith(fontSize: 18.5),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 6,
                              children: <Widget>[
                                Text(
                                  '${tone.label} • ${item.wordCount} words',
                                  style: RocTypeTypography.uiFooterCaption(
                                    color: RocTypeColors.accentTerracotta,
                                  ),
                                ),
                                Wrap(
                                  spacing: 4,
                                  children: <Widget>[
                                    IconButton(
                                      icon: const Icon(
                                        Icons.copy_rounded,
                                        size: 18,
                                      ),
                                      onPressed: () =>
                                          shareService.copyPolishedText(text),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.ios_share_rounded,
                                        size: 18,
                                      ),
                                      onPressed: () =>
                                          shareService.shareAnywhere(text),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 18,
                                      ),
                                      onPressed: () => ref
                                          .read(rocDatabaseProvider)
                                          .deleteHistoryItem(item.id),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (_, _) => const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
