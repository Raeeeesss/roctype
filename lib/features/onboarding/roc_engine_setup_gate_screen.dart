import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roc_type/core/audio/roc_sound_effects.dart';
import 'package:roc_type/core/haptics/roc_haptics.dart';
import 'package:roc_type/core/theme/roc_type_colors.dart';
import 'package:roc_type/core/theme/roc_type_typography.dart';
import 'package:roc_type/core/widgets/roc_glass_and_icons.dart';
import 'package:roc_type/features/account/roc_account_service.dart';
import 'package:roc_type/features/settings/offline_model_manager.dart';
import 'package:roc_type/features/studio/widgets/roc_editorial_widgets.dart';

/// **User-Paced RocType Engine Download & Activation Screen (`/engine-setup`)**
///
/// Clearly presents all required **RocType Core Engines** and waits for the user
/// to activate/download and explicitly tap **"Continue to RocType"** — NEVER
/// rushing past or auto-skipping on a background timer!
class RocEngineSetupGateScreen extends ConsumerStatefulWidget {
  const RocEngineSetupGateScreen({super.key});

  @override
  ConsumerState<RocEngineSetupGateScreen> createState() =>
      _RocEngineSetupGateScreenState();
}

class _RocEngineSetupGateScreenState
    extends ConsumerState<RocEngineSetupGateScreen> {
  double _progress = 0.0;
  String _currentStepLabel =
      'Tap below to download and activate required RocType Core Engines.';
  bool _isProvisioning = false;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final ready = await ref
          .read(offlineModelManagerProvider.notifier)
          .isMandatorySuiteReady();
      if (!mounted) return;
      if (ready) {
        setState(() {
          _completed = true;
          _progress = 1.0;
          _currentStepLabel = 'All required RocType Core Engines are active.';
        });
      }
    });
  }

  Future<void> _startEngineProvisioning() async {
    if (_isProvisioning) return;
    await RocHaptics.tapLight();
    setState(() {
      _isProvisioning = true;
      _completed = false;
      _progress = 0.08;
      _currentStepLabel = 'Preparing RocType Core Engines…';
    });

    final manager = ref.read(offlineModelManagerProvider.notifier);
    final ok = await manager.provisionMandatoryCoreSuite(
      onProgress: (pct, stepTitle) {
        if (!mounted) return;
        setState(() {
          _progress = pct;
          _currentStepLabel = stepTitle;
        });
      },
    );

    if (!mounted) return;
    setState(() {
      _isProvisioning = false;
      _completed = ok;
      if (ok) {
        _progress = 1.0;
        _currentStepLabel =
            'All required RocType Core Engines are verified and ready!';
      } else {
        _currentStepLabel = 'Setup paused — tap below to retry.';
      }
    });

    if (ok) {
      unawaited(RocSoundEffects.playSoftCompletionCue());
    }
  }

  void _continueToWorkspace() {
    RocHaptics.tapLight();
    final account = ref.read(rocAccountProvider);
    if (account.hasCompletedOnboarding) {
      context.go('/');
    } else {
      context.go('/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);
    final pctInt = (_progress.clamp(0.0, 1.0) * 100).round();

    return Scaffold(
      backgroundColor: palette.canvas,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const RocTypeMark(size: 62),
                  const SizedBox(height: 16),
                  Text(
                    'Setting Up RocType Engines',
                    textAlign: TextAlign.center,
                    style: RocTypeTypography.editorialSheetTitle(
                      color: palette.inkPrimary,
                    ).copyWith(fontSize: 25),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Activate the required RocType speech, noise shield, and dialect memory engines below for 100% accurate voice typing.',
                    textAlign: TextAlign.center,
                    style: RocTypeTypography.uiBodyMuted(
                      color: palette.inkSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),

                  RocGlassContainer(
                    padding: const EdgeInsets.all(18),
                    highlighted: _completed,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _EngineRowItem(
                          palette: palette,
                          iconKind: RocVectorIconKind.neuralCore,
                          title: 'RocType Malayalam Core Engine (131 MB)',
                          subtitle: 'Required • Offline neural Malayalam speech',
                          done: _completed || _progress >= 0.45,
                          active: _isProvisioning && _progress < 0.45,
                        ),
                        const SizedBox(height: 12),
                        _EngineRowItem(
                          palette: palette,
                          iconKind: RocVectorIconKind.noiseShield,
                          title: 'RocType Noise Shield Engine (2.2 MB)',
                          subtitle: 'Required • Filters room, fan & traffic noise',
                          done: _completed || _progress >= 0.75,
                          active: _isProvisioning &&
                              _progress >= 0.45 &&
                              _progress < 0.75,
                        ),
                        const SizedBox(height: 12),
                        _EngineRowItem(
                          palette: palette,
                          iconKind: RocVectorIconKind.dialectGlobe,
                          title: 'RocType Dialect & Stutter Memory (1.4 MB)',
                          subtitle:
                              'Required • Comfort-zone phrasing & duplicate compression',
                          done: _completed || _progress >= 0.92,
                          active: _isProvisioning &&
                              _progress >= 0.75 &&
                              _progress < 0.92,
                        ),
                        const SizedBox(height: 12),
                        _EngineRowItem(
                          palette: palette,
                          iconKind: RocVectorIconKind.translateBridge,
                          title: 'RocType 209+ Language Voice & Translate',
                          subtitle: 'Required • Global speech & meaning translation',
                          done: _completed || _progress >= 1.0,
                          active: _isProvisioning &&
                              _progress >= 0.92 &&
                              _progress < 1.0,
                        ),
                        if (_isProvisioning || _completed) ...<Widget>[
                          const SizedBox(height: 16),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              minHeight: 6,
                              value: _progress.clamp(0.04, 1.0),
                              color: RocTypeColors.statusSageGreen,
                              backgroundColor: palette.border,
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                _currentStepLabel,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: RocTypeTypography.uiFooterCaption(
                                  color: palette.inkSecondary,
                                ),
                              ),
                            ),
                            if (_isProvisioning || _completed) ...<Widget>[
                              const SizedBox(width: 8),
                              Text(
                                '$pctInt%',
                                style: RocTypeTypography.uiCardTitle(
                                  color: _completed
                                      ? RocTypeColors.statusSageGreen
                                      : palette.inkPrimary,
                                ).copyWith(fontSize: 13),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isProvisioning
                          ? null
                          : (_completed
                              ? _continueToWorkspace
                              : _startEngineProvisioning),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: palette.ctaFill,
                        foregroundColor: palette.ctaText,
                        elevation: 0,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        _isProvisioning
                            ? 'Activating RocType Engines…'
                            : (_completed
                                ? 'Continue to RocType'
                                : 'Download & Activate Required Engines'),
                        style: RocTypeTypography.uiPillCta(
                          color: palette.ctaText,
                        ),
                      ),
                    ),
                  ),
                  if (!_completed && !_isProvisioning) ...<Widget>[
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _continueToWorkspace,
                      child: Text(
                        'Remind Me Later',
                        style: RocTypeTypography.uiFooterCaption(
                          color: palette.inkSecondary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EngineRowItem extends StatelessWidget {
  const _EngineRowItem({
    required this.palette,
    required this.iconKind,
    required this.title,
    required this.subtitle,
    required this.done,
    required this.active,
  });

  final RocEditorialPalette palette;
  final RocVectorIconKind iconKind;
  final String title;
  final String subtitle;
  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        RocVectorIconBadge(
          kind: iconKind,
          size: 36,
          active: done || active,
          accentColor: done ? RocTypeColors.statusSageGreen : null,
        ),
        const SizedBox(width: 12),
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
            size: 19,
            color: RocTypeColors.statusSageGreen,
          )
        else if (active)
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: palette.inkPrimary,
            ),
          )
        else
          Icon(
            Icons.radio_button_unchecked_rounded,
            size: 18,
            color: palette.inkMuted,
          ),
      ],
    );
  }
}
