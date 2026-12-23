import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/features/history/history_screen.dart';
import 'package:roc_type/features/memory_engine/roc_memory_screen.dart';
import 'package:roc_type/features/onboarding/onboarding_wizard_screen.dart';
import 'package:roc_type/features/onboarding/roc_engine_setup_gate_screen.dart';
import 'package:roc_type/features/onboarding/splash_screen.dart';
import 'package:roc_type/features/paywall/editorial_paywall_screen.dart';
import 'package:roc_type/features/settings/settings_screen.dart';
import 'package:roc_type/features/shell/roc_main_shell.dart';
import 'package:roc_type/features/studio/live_dictation_screen.dart';

final rocRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: <RouteBase>[
      GoRoute(
        path: '/splash',
        builder: (context, state) => const RocSplashScreen(),
      ),
      GoRoute(
        path: '/engine-setup',
        builder: (context, state) => const RocEngineSetupGateScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const RocOnboardingWizardScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) {
          final tabParam = int.tryParse(state.uri.queryParameters['tab'] ?? '');
          return RocMainShell(initialTabIndex: tabParam ?? 0);
        },
      ),
      GoRoute(
        path: '/dictate',
        builder: (context, state) {
          final toneParam = state.uri.queryParameters['tone'] ?? 'EXECUTIVE';
          final langParam = state.uri.queryParameters['lang'];
          final fromKb = state.uri.queryParameters['handoff'] == '1' ||
              state.uri.queryParameters['return'] == 'auto';
          final autoStart =
              state.uri.queryParameters['autostart'] == '1' || fromKb;
          return LiveDictationScreen(
            initialTone: RocTone.fromDb(toneParam),
            initialLanguage: langParam != null
                ? RocVoiceLanguage.fromCode(langParam)
                : null,
            autoStartCapture: autoStart,
            fromKeyboardHandoff: fromKb,
          );
        },
      ),
      GoRoute(
        path: '/memory',
        builder: (context, state) => const RocMemoryScreen(),
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => const HistoryArchiveScreen(),
      ),
      GoRoute(
        path: '/paywall',
        builder: (context, state) => const EditorialPaywallScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsAndModelsScreen(),
      ),
    ],
  );
});
