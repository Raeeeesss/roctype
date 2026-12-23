import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/router/roc_router.dart';
import 'package:roc_type/core/theme/warm_editorial_theme.dart';
import 'package:roc_type/features/gec_rewriter/roc_polish_pipeline.dart';
import 'package:roc_type/features/keyboard_bridge/roc_share_and_keyboard_service.dart';
import 'package:roc_type/features/paywall/roc_entitlement_service.dart';
import 'package:roc_type/features/settings/offline_model_manager.dart';
import 'package:roc_type/features/voice_engine/roc_voice_capture_engine.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: RocTypeApp(),
    ),
  );
}

class RocTypeApp extends ConsumerStatefulWidget {
  const RocTypeApp({super.key});

  @override
  ConsumerState<RocTypeApp> createState() => _RocTypeAppState();
}

class _RocTypeAppState extends ConsumerState<RocTypeApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final isHeadlessTest =
          WidgetsBinding.instance.runtimeType.toString().contains('Test');
      unawaited(ref.read(rocEntitlementProvider.notifier).initialize());
      if (!isHeadlessTest) {
        // Pre-warm bundled AI4Bharat IndicConformer Malayalam in the background
        // so tapping Speak in മലയാളം starts with zero delay!
        unawaited(
          ref.read(rocVoiceCaptureEngineProvider).ensureMalayalamModelReady(),
        );
      }

      final kbBridge = ref.read(rocShareAndKeyboardServiceProvider);
      kbBridge.onExternalDictationDeepLink = (toneRaw, langRaw) {
        ref.read(rocRouterProvider).go(
              '/dictate?tone=$toneRaw&lang=$langRaw&autostart=1&handoff=1',
            );
      };

      await ref
          .read(offlineModelManagerProvider.notifier)
          .scanInstalledModels();
      final liteRtStatus =
          ref.read(offlineModelManagerProvider)['roc_gemma_gec_litert'];
      if (liteRtStatus?.isInstalled == true &&
          liteRtStatus?.localPath != null) {
        ref.read(onDeviceSlmServiceProvider).activeLiteRtModelPath =
            liteRtStatus!.localPath;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(rocRouterProvider);
    final isDarkPaper = ref.watch(darkEditorialModeProvider);

    return MaterialApp.router(
      title: RocConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: WarmEditorialTheme.light(),
      darkTheme: WarmEditorialTheme.darkPaper(),
      themeMode: isDarkPaper ? ThemeMode.dark : ThemeMode.light,
      routerConfig: router,
    );
  }
}
