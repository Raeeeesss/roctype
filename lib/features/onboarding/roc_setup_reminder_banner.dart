import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roc_type/core/haptics/roc_haptics.dart';
import 'package:roc_type/core/theme/roc_type_colors.dart';
import 'package:roc_type/core/theme/roc_type_typography.dart';
import 'package:roc_type/core/widgets/roc_glass_and_icons.dart';
import 'package:roc_type/features/keyboard_bridge/roc_share_and_keyboard_service.dart';
import 'package:roc_type/features/settings/offline_model_manager.dart';
import 'package:roc_type/features/voice_engine/roc_voice_capture_engine.dart';

/// **Periodic In-App Smart Setup Reminder Notification Banner (`RocSetupReminderBanner`)**
///
/// Whenever a user skips any essential post-splash step (Microphone/Speech permission,
/// RocType System Keyboard activation, or Required RocType Core Engine download),
/// gently displays an Apple-style notification banner at the top of the workspace
/// and periodically re-prompts every 75 seconds (and on app resume) if dismissed
/// until all required permissions and downloads are completed.
class RocSetupReminderBanner extends ConsumerStatefulWidget {
  const RocSetupReminderBanner({
    super.key,
    this.debugSimulateIncompleteForTest = false,
  });

  final bool debugSimulateIncompleteForTest;

  @override
  ConsumerState<RocSetupReminderBanner> createState() =>
      _RocSetupReminderBannerState();
}

class _RocSetupReminderBannerState extends ConsumerState<RocSetupReminderBanner>
    with WidgetsBindingObserver {
  bool _checkedOnce = false;
  bool _micGranted = true;
  bool _speechGranted = true;
  bool _keyboardEnabled = true;
  bool _coreEnginesReady = true;
  bool _snoozedTemporarily = false;
  Timer? _periodicReminderTimer;

  bool get _isAutomatedTest =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  bool get _hasMissingItems =>
      !_micGranted || !_speechGranted || !_keyboardEnabled || !_coreEnginesReady;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.debugSimulateIncompleteForTest) {
      _checkedOnce = true;
      _micGranted = false;
      _speechGranted = false;
      _keyboardEnabled = false;
      _coreEnginesReady = false;
    } else if (!_isAutomatedTest) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_refreshReadiness());
      });
      // Periodic reminder: resurface snoozed banner every 75s if setup is still incomplete
      _periodicReminderTimer = Timer.periodic(
        const Duration(seconds: 75),
        (_) {
          if (!mounted) return;
          setState(() => _snoozedTemporarily = false);
          unawaited(_refreshReadiness());
        },
      );
    }
  }

  @override
  void dispose() {
    _periodicReminderTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_isAutomatedTest) {
      setState(() => _snoozedTemporarily = false);
      unawaited(_refreshReadiness());
    }
  }

  Future<void> _refreshReadiness() async {
    if (widget.debugSimulateIncompleteForTest) return;
    try {
      final perms =
          await ref.read(rocVoiceCaptureEngineProvider).checkPermissions();
      final kb = await ref
          .read(rocShareAndKeyboardServiceProvider)
          .isRocKeyboardEnabled();
      final engines = await ref
          .read(offlineModelManagerProvider.notifier)
          .isMandatorySuiteReady();
      if (!mounted) return;
      setState(() {
        _checkedOnce = true;
        _micGranted = perms.microphoneGranted;
        _speechGranted = perms.speechRecognitionGranted;
        _keyboardEnabled = kb;
        _coreEnginesReady = engines;
      });
    } catch (_) {}
  }

  String _missingSummaryText() {
    final missing = <String>[];
    if (!_micGranted || ! _speechGranted) missing.add('Voice Permission');
    if (!_keyboardEnabled) missing.add('RocType Keyboard');
    if (!_coreEnginesReady) missing.add('Core Engines');
    return 'Setup Needed: ${missing.join(' • ')}';
  }

  Future<void> _openInteractiveSetupChecklist() async {
    unawaited(RocHaptics.tapLight());
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _InteractiveSetupChecklistSheet(
        onUpdated: _refreshReadiness,
      ),
    );
    await _refreshReadiness();
  }

  @override
  Widget build(BuildContext context) {
    if ((!widget.debugSimulateIncompleteForTest && _isAutomatedTest) ||
        !_checkedOnce ||
        !_hasMissingItems ||
        _snoozedTemporarily) {
      return const SizedBox.shrink();
    }

    final palette = RocEditorialPalette.of(context);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
        child: RocGlassContainer(
          borderRadius: 16,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          highlighted: true,
          child: Row(
            children: <Widget>[
              const RocVectorIconBadge(
                kind: RocVectorIconKind.actionBell,
                size: 32,
                active: true,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      _missingSummaryText(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RocTypeTypography.uiCardTitle(
                        color: palette.inkPrimary,
                      ).copyWith(fontSize: 12.8),
                    ),
                    Text(
                      'Allow required permissions & downloads for full voice typing.',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RocTypeTypography.uiFooterCaption(
                        color: palette.inkSecondary,
                      ).copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              ElevatedButton(
                onPressed: _openInteractiveSetupChecklist,
                style: ElevatedButton.styleFrom(
                  backgroundColor: palette.ctaFill,
                  foregroundColor: palette.ctaText,
                  elevation: 0,
                  visualDensity: VisualDensity.compact,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  shape: const StadiumBorder(),
                ),
                child: const Text(
                  'Fix Now',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 2),
              InkWell(
                borderRadius: BorderRadius.circular(99),
                onTap: () {
                  RocHaptics.tapLight();
                  setState(() => _snoozedTemporarily = true);
                },
                child: Padding(
                  padding: const EdgeInsets.all(5),
                  child: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: palette.inkMuted,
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

class _InteractiveSetupChecklistSheet extends ConsumerStatefulWidget {
  const _InteractiveSetupChecklistSheet({required this.onUpdated});

  final Future<void> Function() onUpdated;

  @override
  ConsumerState<_InteractiveSetupChecklistSheet> createState() =>
      _InteractiveSetupChecklistSheetState();
}

class _InteractiveSetupChecklistSheetState
    extends ConsumerState<_InteractiveSetupChecklistSheet> {
  bool _micOk = false;
  bool _speechOk = false;
  bool _kbOk = false;
  bool _enginesOk = false;
  bool _installingEngines = false;
  double _engineProgress = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_reload());
    });
  }

  Future<void> _reload() async {
    try {
      final perms =
          await ref.read(rocVoiceCaptureEngineProvider).checkPermissions();
      final kb = await ref
          .read(rocShareAndKeyboardServiceProvider)
          .isRocKeyboardEnabled();
      final eng = await ref
          .read(offlineModelManagerProvider.notifier)
          .isMandatorySuiteReady();
      if (!mounted) return;
      setState(() {
        _micOk = perms.microphoneGranted;
        _speechOk = perms.speechRecognitionGranted;
        _kbOk = kb;
        _enginesOk = eng;
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);
    final isIos = !kIsWeb && Platform.isIOS;

    return RocGlassContainer(
      borderRadius: 26,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Complete RocType Setup',
              style: RocTypeTypography.editorialSheetTitle(
                color: palette.inkPrimary,
              ).copyWith(fontSize: 21),
            ),
            const SizedBox(height: 4),
            Text(
              'Enable each required item below so voice dictation, translation, and keyboard features work seamlessly.',
              style: RocTypeTypography.uiBodyMuted(color: palette.inkSecondary),
            ),
            const SizedBox(height: 16),

            // 1. Voice Permissions
            _ChecklistTile(
              palette: palette,
              iconKind: RocVectorIconKind.tabVoiceMic,
              title: 'Microphone & Speech Access',
              subtitle: (_micOk && _speechOk)
                  ? 'Allowed and ready'
                  : 'Required to capture and transcribe your voice',
              done: _micOk && _speechOk,
              actionLabel: 'Allow',
              onAction: () async {
                await ref
                    .read(rocVoiceCaptureEngineProvider)
                    .requestPermissions();
                await _reload();
                await widget.onUpdated();
              },
            ),
            const SizedBox(height: 10),

            // 2. RocType Keyboard
            _ChecklistTile(
              palette: palette,
              iconKind: RocVectorIconKind.tabKeyboardGrid,
              title: 'RocType System Keyboard',
              subtitle: _kbOk
                  ? 'Enabled on device'
                  : (isIos
                      ? 'Settings → Keyboards → Enable RocType & Allow Full Access'
                      : 'Enable RocType in System Keyboard Settings'),
              done: _kbOk,
              actionLabel: 'Open Settings',
              onAction: () async {
                await ref
                    .read(rocShareAndKeyboardServiceProvider)
                    .openSystemKeyboardSetup();
                await _reload();
                await widget.onUpdated();
              },
            ),
            const SizedBox(height: 10),

            // 3. Required RocType Core Engines
            _ChecklistTile(
              palette: palette,
              iconKind: RocVectorIconKind.neuralCore,
              title: 'Required RocType Core Engines',
              subtitle: _enginesOk
                  ? 'Malayalam Core, Noise Shield & Dialect Memory active'
                  : (_installingEngines
                      ? 'Installing… ${(_engineProgress * 100).round()}%'
                      : 'Required offline neural speech & noise shield engines'),
              done: _enginesOk,
              actionLabel: _installingEngines ? 'Wait…' : 'Install',
              onAction: _installingEngines
                  ? null
                  : () async {
                      setState(() {
                        _installingEngines = true;
                        _engineProgress = 0.1;
                      });
                      await ref
                          .read(offlineModelManagerProvider.notifier)
                          .provisionMandatoryCoreSuite(
                            onProgress: (pct, _) {
                              if (mounted) {
                                setState(() => _engineProgress = pct);
                              }
                            },
                          );
                      if (mounted) {
                        setState(() => _installingEngines = false);
                      }
                      await _reload();
                      await widget.onUpdated();
                    },
            ),

            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: palette.ctaFill,
                foregroundColor: palette.ctaText,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: const StadiumBorder(),
              ),
              child: Text(
                (_micOk && _speechOk && _kbOk && _enginesOk)
                    ? 'All Set — Done'
                    : 'Close for Now',
                style: RocTypeTypography.uiPillCta(color: palette.ctaText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChecklistTile extends StatelessWidget {
  const _ChecklistTile({
    required this.palette,
    required this.iconKind,
    required this.title,
    required this.subtitle,
    required this.done,
    required this.actionLabel,
    required this.onAction,
  });

  final RocEditorialPalette palette;
  final RocVectorIconKind iconKind;
  final String title;
  final String subtitle;
  final bool done;
  final String actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: <Widget>[
          RocVectorIconBadge(
            kind: iconKind,
            size: 34,
            active: done,
            accentColor: done ? RocTypeColors.statusSageGreen : null,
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
          const SizedBox(width: 8),
          if (done)
            const Icon(
              Icons.check_circle_rounded,
              color: RocTypeColors.statusSageGreen,
              size: 20,
            )
          else
            OutlinedButton(
              onPressed: onAction,
              style: OutlinedButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                shape: const StadiumBorder(),
                side: BorderSide(color: palette.inkPrimary),
              ),
              child: Text(
                actionLabel,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: palette.inkPrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
