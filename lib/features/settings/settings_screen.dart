import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roc_type/core/theme/roc_type_colors.dart';
import 'package:roc_type/core/theme/roc_type_typography.dart';
import 'package:roc_type/core/theme/warm_editorial_theme.dart';
import 'package:roc_type/core/widgets/roc_glass_and_icons.dart';
import 'package:roc_type/features/account/roc_account_service.dart';
import 'package:roc_type/features/assistant_bot/roc_assistant_bot.dart';
import 'package:roc_type/features/keyboard_bridge/roc_share_and_keyboard_service.dart';
import 'package:roc_type/features/paywall/roc_entitlement_service.dart';
import 'package:roc_type/features/settings/offline_model_manager.dart';
import 'package:roc_type/features/studio/widgets/roc_editorial_widgets.dart';

/// Focused **Account & Settings** Tab for **RocType**:
/// - Account Profile & Sign In / Sign Out
/// - RocType Pro Subscription Plan Status
/// - Voice Recognition Engines (Built-in Offline Malayalam AI + Native Live Speech + Optional Packs)
/// - Dark Paper Appearance, History Archive, and Replay Setup Wizard
class SettingsAndModelsScreen extends ConsumerStatefulWidget {
  const SettingsAndModelsScreen({
    super.key,
    this.embeddedInTab = false,
  });

  final bool embeddedInTab;

  @override
  ConsumerState<SettingsAndModelsScreen> createState() =>
      _SettingsAndModelsScreenState();
}

class _SettingsAndModelsScreenState
    extends ConsumerState<SettingsAndModelsScreen> {
  bool _coreSuiteReady = true;
  bool _activatingCoreSuite = false;
  double _coreProgress = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final manager = ref.read(offlineModelManagerProvider.notifier);
      await manager.scanInstalledModels();
      final ready = await manager.isMandatorySuiteReady();
      if (mounted) {
        setState(() => _coreSuiteReady = ready);
      }
    });
  }

  Future<void> _activateCoreSuiteNow() async {
    if (_activatingCoreSuite) return;
    setState(() {
      _activatingCoreSuite = true;
      _coreProgress = 0.08;
    });
    final ok = await ref
        .read(offlineModelManagerProvider.notifier)
        .provisionMandatoryCoreSuite(
          onProgress: (pct, _) {
            if (mounted) setState(() => _coreProgress = pct);
          },
        );
    if (!mounted) return;
    setState(() {
      _activatingCoreSuite = false;
      _coreSuiteReady = ok;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);
    final isDarkPaper = ref.watch(darkEditorialModeProvider);
    final account = ref.watch(rocAccountProvider);
    final entitlement = ref.watch(rocEntitlementProvider);
    final modelStatuses = ref.watch(offlineModelManagerProvider);
    final kbService = ref.watch(rocShareAndKeyboardServiceProvider);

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
                          'Account & Settings',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: RocTypeTypography.editorialSheetTitle(
                            color: palette.inkPrimary,
                          ).copyWith(fontSize: 21),
                        ),
                      ),
                    ] else ...<Widget>[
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
                          'Account & Settings',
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
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // 1. Account & Sign-In Frosted Glass Card
                    Material(
                      color: Colors.transparent,
                      child: RocGlassContainer(
                        borderRadius: 22,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                          Row(
                            children: <Widget>[
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: account.isSignedIn
                                    ? RocTypeColors.accentTerracotta
                                        .withValues(alpha: 0.16)
                                    : palette.subtle,
                                child: Icon(
                                  account.isSignedIn
                                      ? Icons.person_rounded
                                      : Icons.person_outline_rounded,
                                  color: account.isSignedIn
                                      ? RocTypeColors.accentTerracotta
                                      : palette.inkSecondary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      account.isSignedIn
                                          ? (account.displayName ?? 'RocType User')
                                          : 'Guest Mode',
                                      style: RocTypeTypography.uiCardTitle(
                                        color: palette.inkPrimary,
                                      ),
                                    ),
                                    Text(
                                      account.isSignedIn
                                          ? (account.email ?? '')
                                          : 'Sign in to sync your RocType Pro subscription',
                                      style: RocTypeTypography.uiFooterCaption(
                                        color: palette.inkSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (account.isSignedIn)
                                TextButton(
                                  onPressed: () async {
                                    await ref
                                        .read(rocAccountProvider.notifier)
                                        .signOut();
                                    await ref
                                        .read(rocEntitlementProvider.notifier)
                                        .syncAccountUserId(null);
                                  },
                                  child: Text(
                                    'Sign Out',
                                    style: RocTypeTypography.uiFooterCaption(
                                      color: palette.inkSecondary,
                                    ),
                                  ),
                                )
                              else
                                ElevatedButton(
                                  onPressed: () async {
                                    final ok =
                                        await RocSignInSheet.show(context);
                                    if (ok) {
                                      final uid =
                                          ref.read(rocAccountProvider).userId;
                                      await ref
                                          .read(rocEntitlementProvider.notifier)
                                          .syncAccountUserId(uid);
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: palette.ctaFill,
                                    foregroundColor: palette.ctaText,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    shape: const StadiumBorder(),
                                  ),
                                  child: const Text('Sign In'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Divider(color: palette.border),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              Icons.workspace_premium_rounded,
                              color: entitlement.isProActive
                                  ? RocTypeColors.statusSageGreen
                                  : RocTypeColors.accentTerracotta,
                            ),
                            title: Text(
                              entitlement.isProActive
                                  ? 'RocType Pro Active'
                                  : 'Free Plan (${entitlement.remainingFreeToday} polishes left today)',
                              style: RocTypeTypography.uiCardTitle(
                                color: palette.inkPrimary,
                              ),
                            ),
                            subtitle: Text(
                              entitlement.isProActive
                                  ? 'Unlimited multilingual voice typing & polishing unlocked'
                                  : 'Upgrade for unlimited voice dictation & keyboard themes',
                              style: RocTypeTypography.uiFooterCaption(
                                color: palette.inkSecondary,
                              ),
                            ),
                            trailing: Icon(
                              Icons.chevron_right_rounded,
                              color: palette.inkMuted,
                            ),
                            onTap: () => context.push('/paywall'),
                          ),
                        ],
                      ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 2. App Controls, AI Assistant & Setup Replay Card
                    Material(
                      color: Colors.transparent,
                      child: RocGlassContainer(
                        borderRadius: 22,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: <Widget>[
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              'Dark Editorial Paper',
                              style: RocTypeTypography.uiCardTitle(
                                color: palette.inkPrimary,
                              ),
                            ),
                            subtitle: Text(
                              'Warm obsidian theme for night typing',
                              style: RocTypeTypography.uiFooterCaption(
                                color: palette.inkSecondary,
                              ),
                            ),
                            value: isDarkPaper,
                            onChanged: (val) => ref
                                .read(darkEditorialModeProvider.notifier)
                                .setDark(val),
                          ),
                          Divider(color: palette.border),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              Icons.history_rounded,
                              color: palette.inkPrimary,
                            ),
                            title: Text(
                              'Dictation History Archive',
                              style: RocTypeTypography.uiCardTitle(
                                color: palette.inkPrimary,
                              ),
                            ),
                            subtitle: Text(
                              'View or clear encrypted on-device transcripts',
                              style: RocTypeTypography.uiFooterCaption(
                                color: palette.inkSecondary,
                              ),
                            ),
                            trailing: Icon(
                              Icons.chevron_right_rounded,
                              color: palette.inkMuted,
                            ),
                            onTap: () => context.push('/history'),
                          ),
                          Divider(color: palette.border),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              Icons.school_outlined,
                              color: palette.inkPrimary,
                            ),
                            title: Text(
                              'Replay Step-by-Step Setup Guide',
                              style: RocTypeTypography.uiCardTitle(
                                color: palette.inkPrimary,
                              ),
                            ),
                            subtitle: Text(
                              'Walk through permissions, language & keyboard setup again',
                              style: RocTypeTypography.uiFooterCaption(
                                color: palette.inkSecondary,
                              ),
                            ),
                            trailing: Icon(
                              Icons.chevron_right_rounded,
                              color: palette.inkMuted,
                            ),
                            onTap: () => context.push('/onboarding'),
                          ),
                          Divider(color: palette.border),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              Icons.keyboard_alt_outlined,
                              color: palette.inkPrimary,
                            ),
                            title: Text(
                              'Open OS Keyboard Settings',
                              style: RocTypeTypography.uiCardTitle(
                                color: palette.inkPrimary,
                              ),
                            ),
                            trailing: Icon(
                              Icons.open_in_new_rounded,
                              size: 18,
                              color: palette.inkMuted,
                            ),
                            onTap: () => kbService.openSystemKeyboardSetup(),
                          ),
                          Divider(color: palette.border),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const RocOriginalBotOrb(size: 28),
                            title: Text(
                              'Ask RocType AI Assistant',
                              style: RocTypeTypography.uiCardTitle(
                                color: palette.inkPrimary,
                              ),
                            ),
                            subtitle: Text(
                              '100% free A-to-Z help & live app diagnostics',
                              style: RocTypeTypography.uiFooterCaption(
                                color: palette.inkSecondary,
                              ),
                            ),
                            trailing: Icon(
                              Icons.chevron_right_rounded,
                              color: palette.inkMuted,
                            ),
                            onTap: () => RocAssistantChatSheet.show(context),
                          ),
                        ],
                      ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // 3. RocType Core & Optional Speech Engines
                    Text(
                      'Speech & AI Engines',
                      style: RocTypeTypography.editorialSheetTitle(
                        color: palette.inkPrimary,
                      ).copyWith(fontSize: 19),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _coreSuiteReady
                          ? 'All required RocType Core Engines are 100% free and active on device.'
                          : 'Required RocType Core Engines need activation for full offline voice accuracy.',
                      style: RocTypeTypography.uiFooterCaption(
                        color: palette.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    RocGlassContainer(
                      padding: const EdgeInsets.all(15),
                      borderRadius: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _CoreEngineBadgeRow(
                            palette: palette,
                            iconKind: RocVectorIconKind.neuralCore,
                            title: 'RocType Malayalam Core Engine',
                            subtitle: 'Built-in offline neural Malayalam recognition',
                            active: _coreSuiteReady,
                          ),
                          const SizedBox(height: 10),
                          _CoreEngineBadgeRow(
                            palette: palette,
                            iconKind: RocVectorIconKind.dialectGlobe,
                            title: 'RocType Live Multilingual Speech Engine',
                            subtitle: 'Real-time streaming voice across 209+ languages',
                            active: true,
                          ),
                          const SizedBox(height: 10),
                          _CoreEngineBadgeRow(
                            palette: palette,
                            iconKind: RocVectorIconKind.noiseShield,
                            title: 'RocType Noise Shield Engine',
                            subtitle: 'Ambient room, fan & traffic noise isolation',
                            active: _coreSuiteReady,
                          ),
                          const SizedBox(height: 10),
                          _CoreEngineBadgeRow(
                            palette: palette,
                            iconKind: RocVectorIconKind.smartSpark,
                            title: 'RocType Dialect & Stutter Memory Engine',
                            subtitle:
                                'Regional comfort-zone phrasing & duplicate compression',
                            active: _coreSuiteReady,
                          ),
                          if (!_coreSuiteReady) ...<Widget>[
                            const SizedBox(height: 14),
                            if (_activatingCoreSuite)
                              LinearProgressIndicator(
                                value: _coreProgress.clamp(0.05, 1.0),
                                minHeight: 5,
                                color: RocTypeColors.statusSageGreen,
                                backgroundColor: palette.border,
                              )
                            else
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _activateCoreSuiteNow,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: palette.ctaFill,
                                    foregroundColor: palette.ctaText,
                                    elevation: 0,
                                    shape: const StadiumBorder(),
                                  ),
                                  child: const Text(
                                    'Activate Required Core Engines',
                                  ),
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),
                    Text(
                      'Optional Offline Expansion Packs',
                      style: RocTypeTypography.uiCardTitle(
                        color: palette.inkSecondary,
                      ).copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    for (final pack
                        in OfflineModelManagerNotifier.optionalExpansionPacks) ...<Widget>[
                      _ModelPackCard(
                        pack: pack,
                        status: modelStatuses[pack.id] ??
                            ModelDownloadStatus.notInstalled,
                        palette: palette,
                        onDownload: () => ref
                            .read(offlineModelManagerProvider.notifier)
                            .downloadOrResumePack(pack),
                        onDelete: () => ref
                            .read(offlineModelManagerProvider.notifier)
                            .removeInstalledPack(pack),
                      ),
                      const SizedBox(height: 10),
                    ],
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

class _CoreEngineBadgeRow extends StatelessWidget {
  const _CoreEngineBadgeRow({
    required this.palette,
    required this.iconKind,
    required this.title,
    required this.subtitle,
    this.active = true,
  });

  final RocEditorialPalette palette;
  final RocVectorIconKind iconKind;
  final String title;
  final String subtitle;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        RocVectorIconBadge(
          kind: iconKind,
          size: 34,
          active: active,
          accentColor: active ? RocTypeColors.statusSageGreen : null,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: RocTypeTypography.uiCardTitle(
                  color: palette.inkPrimary,
                ).copyWith(fontSize: 13.5),
              ),
              Text(
                subtitle,
                style: RocTypeTypography.uiFooterCaption(
                  color: palette.inkSecondary,
                ).copyWith(fontSize: 11.5),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: active ? RocTypeColors.statusSageSurface : palette.subtle,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            active ? 'Active' : 'Pending',
            style: RocTypeTypography.uiFooterCaption(
              color: active ? RocTypeColors.statusSageGreen : palette.inkSecondary,
            ).copyWith(fontSize: 10.5, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _ModelPackCard extends StatelessWidget {
  const _ModelPackCard({
    required this.pack,
    required this.status,
    required this.palette,
    required this.onDownload,
    required this.onDelete,
  });

  final OfflineModelPackSpec pack;
  final ModelDownloadStatus status;
  final RocEditorialPalette palette;
  final VoidCallback onDownload;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isInstalled = status.isInstalled;
    final isDownloading = status.isDownloading;

    return RocGlassContainer(
      padding: const EdgeInsets.all(14),
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const RocVectorIconBadge(
                kind: RocVectorIconKind.neuralCore,
                size: 32,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      pack.title,
                      style: RocTypeTypography.uiCardTitle(
                        color: palette.inkPrimary,
                      ).copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${pack.subtitle} (${pack.sizeLabel})',
                      style: RocTypeTypography.uiFooterCaption(
                        color: palette.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              if (isInstalled)
                TextButton(
                  onPressed: onDelete,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text('Remove'),
                )
              else if (!isDownloading)
                OutlinedButton(
                  onPressed: onDownload,
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    shape: const StadiumBorder(),
                    side: BorderSide(color: palette.border),
                  ),
                  child: const Text(
                    'Download',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
            ],
          ),
          if (isDownloading) ...<Widget>[
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: status.progress.clamp(0.0, 1.0),
              color: RocTypeColors.accentTerracotta,
              backgroundColor: palette.border,
            ),
          ],
        ],
      ),
    );
  }
}
