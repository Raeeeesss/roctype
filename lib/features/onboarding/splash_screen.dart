import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roc_type/core/audio/roc_sound_effects.dart';
import 'package:roc_type/core/theme/roc_type_colors.dart';
import 'package:roc_type/core/theme/roc_type_typography.dart';
import 'package:roc_type/core/widgets/roc_glass_and_icons.dart';
import 'package:roc_type/features/account/roc_account_service.dart';
import 'package:roc_type/features/settings/keyboard_preferences.dart';
import 'package:roc_type/features/settings/offline_model_manager.dart';

/// Clean Warm Editorial Splash Screen (`/splash`) for **RocType**.
/// Displays smoothly on launch, then routes new users into the full step-by-step
/// Questions, Permissions & Engine Setup Wizard (`/onboarding`), or existing users
/// with un-activated core engines into `/engine-setup`.
class RocSplashScreen extends ConsumerStatefulWidget {
  const RocSplashScreen({super.key});

  @override
  ConsumerState<RocSplashScreen> createState() => _RocSplashScreenState();
}

class _RocSplashScreenState extends ConsumerState<RocSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_controller.forward());
      unawaited(RocSoundEffects.playSplashRevealChime());
      unawaited(_bootstrapAndRoute());
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _bootstrapAndRoute() async {
    final minSplashWait =
        Future<void>.delayed(const Duration(milliseconds: 1650));
    late bool enginesReady;

    await Future.wait(<Future<void>>[
      ref.read(rocAccountProvider.notifier).load(),
      ref.read(keyboardPreferencesProvider.notifier).loadSaved(),
      ref
          .read(offlineModelManagerProvider.notifier)
          .isMandatorySuiteReady()
          .then((ready) => enginesReady = ready),
      minSplashWait,
    ]);

    if (!mounted) return;
    final account = ref.read(rocAccountProvider);

    // New users ALWAYS go through the step-by-step Questions, Permissions &
    // Engine Download Setup Wizard first — never skipping past automatically!
    if (!account.hasCompletedOnboarding) {
      context.go('/onboarding');
      return;
    }

    if (!enginesReady) {
      context.go('/engine-setup');
      return;
    }

    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);

    return Scaffold(
      backgroundColor: palette.canvas,
      body: SafeArea(
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final p = _controller.value;
              final titleOpacity =
                  Curves.easeOut.transform(((p - 0.30) / 0.40).clamp(0.0, 1.0));
              final subtitleOpacity =
                  Curves.easeOut.transform(((p - 0.48) / 0.40).clamp(0.0, 1.0));

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    RocAnimatedSplashMark(
                      progress: p,
                      size: 84,
                    ),
                    const SizedBox(height: 22),
                    Opacity(
                      opacity: titleOpacity,
                      child: Text(
                        'RocType',
                        style: RocTypeTypography.editorialSheetTitle(
                          color: palette.inkPrimary,
                        ).copyWith(fontSize: 34, letterSpacing: -0.6),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Opacity(
                      opacity: subtitleOpacity,
                      child: Text(
                        'Speak naturally. Type everywhere.',
                        textAlign: TextAlign.center,
                        style: RocTypeTypography.uiBodyMuted(
                          color: palette.inkSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
