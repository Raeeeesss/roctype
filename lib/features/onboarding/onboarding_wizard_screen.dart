import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/haptics/roc_haptics.dart';
import 'package:roc_type/core/theme/roc_type_colors.dart';
import 'package:roc_type/core/theme/roc_type_typography.dart';
import 'package:roc_type/core/widgets/roc_glass_and_icons.dart';
import 'package:roc_type/features/account/roc_account_service.dart';
import 'package:roc_type/features/keyboard_bridge/roc_share_and_keyboard_service.dart';
import 'package:roc_type/features/settings/keyboard_preferences.dart';
import 'package:roc_type/features/settings/offline_model_manager.dart';
import 'package:roc_type/features/studio/widgets/roc_editorial_widgets.dart';
import 'package:roc_type/features/voice_engine/roc_voice_capture_engine.dart';

/// Clean 5-Step Guided Onboarding Wizard (`/onboarding`) for **RocType**.
/// Every screen covers ONE clear task so any user immediately understands what
/// RocType is and sets it up effortlessly step by step:
/// 1. Welcome & What RocType Does
/// 2. Pick Primary Voice Language (`മലയാളം`, `English`, `हिन्दी`, `العربية`)
/// 3. Enable Microphone & Speech Recognition
/// 4. Activate the RocType System Keyboard (+ Allow Full Access)
/// 5. Sign In (for Pro Subscription sync) or Continue Free
class RocOnboardingWizardScreen extends ConsumerStatefulWidget {
  const RocOnboardingWizardScreen({super.key});

  @override
  ConsumerState<RocOnboardingWizardScreen> createState() =>
      _RocOnboardingWizardScreenState();
}

class _RocOnboardingWizardScreenState
    extends ConsumerState<RocOnboardingWizardScreen>
    with WidgetsBindingObserver {
  static const int _totalSteps = 6;

  int _step = 0;
  bool _micGranted = false;
  bool _speechGranted = false;
  bool _keyboardEnabled = false;
  bool _coreEnginesReady = false;
  bool _installingEngines = false;
  double _engineInstallProgress = 0.0;

  final Set<String> _selectedUseCases = <String>{'WhatsApp & Chat', 'Emails & Work'};
  String _preferredStyleAnswer = 'Natural';

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  String? _signInError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshDeviceStatus();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshDeviceStatus();
    }
  }

  Future<void> _refreshDeviceStatus() async {
    final voice = ref.read(rocVoiceCaptureEngineProvider);
    final kbService = ref.read(rocShareAndKeyboardServiceProvider);
    var mic = false;
    var speech = false;
    var kb = false;
    var engines = false;

    try {
      final perms = await voice.checkPermissions();
      mic = perms.microphoneGranted;
      speech = perms.speechRecognitionGranted;
      kb = await kbService.isRocKeyboardEnabled();
      engines = await ref
          .read(offlineModelManagerProvider.notifier)
          .isMandatorySuiteReady();
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _micGranted = mic;
      _speechGranted = speech;
      _keyboardEnabled = kb;
      _coreEnginesReady = engines;
    });
  }

  Future<void> _requestVoicePermissions() async {
    await RocHaptics.tapLight();
    final voice = ref.read(rocVoiceCaptureEngineProvider);
    final result = await voice.requestPermissions();
    if (!mounted) return;
    setState(() {
      _micGranted = result.microphoneGranted;
      _speechGranted = result.speechRecognitionGranted;
    });
  }

  String _styleCodeFromLabel(String label) {
    return switch (label) {
      'Smart AI' => 'smartAi',
      'Professional' => 'professional',
      _ => 'cleanOnly',
    };
  }

  void _persistStepOneAnswers() {
    ref
        .read(keyboardPreferencesProvider.notifier)
        .setPrimaryUseCases(_selectedUseCases.toList());
    ref
        .read(keyboardPreferencesProvider.notifier)
        .setDefaultEnhanceStyleCode(
          _styleCodeFromLabel(_preferredStyleAnswer),
        );
  }

  Future<void> _finishOnboarding({bool withSignIn = false}) async {
    _persistStepOneAnswers();
    if (withSignIn) {
      final email = _emailController.text.trim();
      if (!email.contains('@') || !email.contains('.')) {
        setState(() {
          _signInError = 'Please enter a valid email address.';
        });
        return;
      }
      await ref.read(rocAccountProvider.notifier).signInWithEmail(
            displayName: _nameController.text.trim(),
            email: email,
          );
    }

    await RocHaptics.polishCompleted();
    await ref.read(rocAccountProvider.notifier).completeOnboarding();
    if (!mounted) return;
    context.go('/');
  }

  void _nextStep() {
    RocHaptics.tapLight();
    if (_step == 0) {
      _persistStepOneAnswers();
    }
    if (_step < _totalSteps - 1) {
      setState(() => _step += 1);
    } else {
      _finishOnboarding();
    }
  }

  void _prevStep() {
    if (_step > 0) {
      RocHaptics.tapLight();
      setState(() => _step -= 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);

    return Scaffold(
      backgroundColor: palette.canvas,
      body: RocAmbientCloudBackdrop(
        child: SafeArea(
          child: Column(
            children: <Widget>[
            // Top Progress Bar & Back/Skip Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Row(
                children: <Widget>[
                  if (_step > 0)
                    IconButton(
                      onPressed: _prevStep,
                      icon: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: palette.inkPrimary,
                      ),
                    )
                  else
                    const SizedBox(width: 44),
                  Expanded(
                    child: Column(
                      children: <Widget>[
                        Text(
                          'Step ${_step + 1} of $_totalSteps',
                          style: RocTypeTypography.uiFooterCaption(
                            color: palette.inkSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: (_step + 1) / _totalSteps,
                            minHeight: 4,
                            backgroundColor: palette.border,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              RocTypeColors.accentTerracotta,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => _finishOnboarding(),
                    child: Text(
                      'Skip',
                      style: RocTypeTypography.uiFooterCaption(
                        color: palette.inkSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Focused Single-Step Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: KeyedSubtree(
                    key: ValueKey<int>(_step),
                    child: _buildCurrentStep(palette),
                  ),
                ),
              ),
            ),

            // Sticky Matte-Black Primary Action Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
              child: _buildBottomButton(palette),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildCurrentStep(RocEditorialPalette palette) {
    return switch (_step) {
      0 => _buildWelcomeStep(palette),
      1 => _buildLanguageStep(palette),
      2 => _buildPermissionStep(palette),
      3 => _buildKeyboardStep(palette),
      4 => _buildEnginesDownloadStep(palette),
      _ => _buildAccountStep(palette),
    };
  }

  Widget _buildWelcomeStep(RocEditorialPalette palette) {
    const useCaseOptions = <String>[
      'WhatsApp & Chat',
      'Emails & Work',
      '209+ Translation',
      'Notes & Study',
    ];
    const styleOptions = <String>['Natural', 'Smart AI', 'Professional'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SizedBox(height: 6),
        const Center(child: RocTypeMark(size: 68)),
        const SizedBox(height: 16),
        Center(
          child: Text(
            'Welcome to RocType',
            textAlign: TextAlign.center,
            style: RocTypeTypography.editorialSheetTitle(
              color: palette.inkPrimary,
            ).copyWith(fontSize: 27),
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text(
            'Tell us how you write so RocType tailors your voice keyboard and AI tone.',
            textAlign: TextAlign.center,
            style: RocTypeTypography.uiBodyMuted(color: palette.inkSecondary),
          ),
        ),
        const SizedBox(height: 20),

        // Interactive Question 1
        Text(
          '1. Where will you use RocType most?',
          style: RocTypeTypography.uiCardTitle(color: palette.inkPrimary)
              .copyWith(fontSize: 14),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: useCaseOptions.map((item) {
            final selected = _selectedUseCases.contains(item);
            return RocStyleGlassChip(
              label: item,
              iconKind: item.contains('Email')
                  ? RocVectorIconKind.actionMail
                  : (item.contains('Translation')
                      ? RocVectorIconKind.translateBridge
                      : RocVectorIconKind.tabTemplatesCompose),
              selected: selected,
              onTap: () {
                RocHaptics.tapLight();
                setState(() {
                  if (selected && _selectedUseCases.length > 1) {
                    _selectedUseCases.remove(item);
                  } else {
                    _selectedUseCases.add(item);
                  }
                });
              },
            );
          }).toList(),
        ),

        const SizedBox(height: 18),

        // Interactive Question 2
        Text(
          '2. Preferred default writing style?',
          style: RocTypeTypography.uiCardTitle(color: palette.inkPrimary)
              .copyWith(fontSize: 14),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: styleOptions.map((styleName) {
            final selected = _preferredStyleAnswer == styleName;
            return RocStyleGlassChip(
              label: styleName,
              iconKind: rocIconForEnhanceLabel(styleName),
              selected: selected,
              onTap: () {
                RocHaptics.tapLight();
                setState(() => _preferredStyleAnswer = styleName);
              },
            );
          }).toList(),
        ),

        const SizedBox(height: 20),
        _FeatureTile(
          palette: palette,
          iconKind: RocVectorIconKind.dialectGlobe,
          title: '209+ Languages & Comfort-Zone Speech',
          subtitle:
              'Offline Malayalam AI + global live speech that understands your natural regional tone.',
        ),
        const SizedBox(height: 10),
        _FeatureTile(
          palette: palette,
          iconKind: RocVectorIconKind.tabKeyboardGrid,
          title: 'Works Inside Every App',
          subtitle:
              'Dictate, translate, and rewrite directly inside WhatsApp, Mail, Messages, and Notes.',
        ),
      ],
    );
  }

  Widget _buildLanguageStep(RocEditorialPalette palette) {
    final prefs = ref.watch(keyboardPreferencesProvider);
    final isAndroid = !kIsWeb && Platform.isAndroid;
    final langs = <RocVoiceLanguage>[
      RocVoiceLanguage.malayalam,
      RocVoiceLanguage.english,
      RocVoiceLanguage.hindi,
      RocVoiceLanguage.arabic,
      if (isAndroid) RocVoiceLanguage.tamil,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Choose Your Voice Language',
          style: RocTypeTypography.editorialSheetTitle(
            color: palette.inkPrimary,
          ).copyWith(fontSize: 25),
        ),
        const SizedBox(height: 6),
        Text(
          'Pick your default language. You can switch languages anytime with 1 tap on the keyboard or voice screen.',
          style: RocTypeTypography.uiBodyMuted(color: palette.inkSecondary),
        ),
        const SizedBox(height: 20),
        for (final lang in langs) ...<Widget>[
          _LanguageChoiceCard(
            palette: palette,
            language: lang,
            selected: prefs.voiceLanguage == lang,
            badge: lang == RocVoiceLanguage.malayalam
                ? 'Built-in Offline Malayalam AI • Pure മലയാളം'
                : 'Native Live Word-by-Word Speech',
            onTap: () {
              RocHaptics.tapLight();
              ref
                  .read(keyboardPreferencesProvider.notifier)
                  .setVoiceLanguage(lang);
            },
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildPermissionStep(RocEditorialPalette palette) {
    final allReady = _micGranted && _speechGranted;
    final kbService = ref.read(rocShareAndKeyboardServiceProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Allow Voice Access',
          style: RocTypeTypography.editorialSheetTitle(
            color: palette.inkPrimary,
          ).copyWith(fontSize: 25),
        ),
        const SizedBox(height: 6),
        Text(
          'RocType needs Microphone and Speech Recognition permission to convert your voice into text.',
          style: RocTypeTypography.uiBodyMuted(color: palette.inkSecondary),
        ),
        const SizedBox(height: 22),
        _PermissionStatusRow(
          palette: palette,
          icon: Icons.mic_rounded,
          title: 'Microphone Access',
          subtitle: 'Captures your voice when you tap Speak.',
          granted: _micGranted,
        ),
        const SizedBox(height: 12),
        _PermissionStatusRow(
          palette: palette,
          icon: Icons.graphic_eq_rounded,
          title: 'Speech Recognition',
          subtitle: 'Streams live English, Hindi, and Arabic dictation.',
          granted: _speechGranted,
        ),
        const SizedBox(height: 20),
        if (!allReady)
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: _requestVoicePermissions,
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.inkPrimary,
                side: BorderSide(color: palette.inkPrimary),
                shape: const StadiumBorder(),
              ),
              icon: const Icon(Icons.check_circle_outline_rounded, size: 19),
              label: const Text('Grant Microphone & Speech Access'),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: RocTypeColors.statusSageGreen.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.check_circle_rounded,
                  color: RocTypeColors.statusSageGreen,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'All voice permissions are enabled and ready.',
                    style: RocTypeTypography.uiCardTitle(
                      color: RocTypeColors.statusSageGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (!allReady) ...<Widget>[
          const SizedBox(height: 10),
          Center(
            child: TextButton(
              onPressed: () => kbService.openSystemKeyboardSetup(),
              child: Text(
                'Already denied? Open App Settings',
                style: RocTypeTypography.uiFooterCaption(
                  color: RocTypeColors.accentTerracotta,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildKeyboardStep(RocEditorialPalette palette) {
    final isIos = !kIsWeb && Platform.isIOS;
    final kbService = ref.read(rocShareAndKeyboardServiceProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Enable RocType Keyboard',
          style: RocTypeTypography.editorialSheetTitle(
            color: palette.inkPrimary,
          ).copyWith(fontSize: 25),
        ),
        const SizedBox(height: 6),
        Text(
          'Follow these 3 quick steps so RocType appears when you tap 🌐 in any app.',
          style: RocTypeTypography.uiBodyMuted(color: palette.inkSecondary),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _NumberedStepRow(
                palette: palette,
                number: '1',
                text: isIos
                    ? 'Tap "Open Keyboard Settings" below and choose Keyboards.'
                    : 'Tap "Open Keyboard Settings" and enable RocType.',
              ),
              const SizedBox(height: 12),
              _NumberedStepRow(
                palette: palette,
                number: '2',
                text: isIos
                    ? 'Toggle RocType ON, then toggle "Allow Full Access" ON (needed for the Speak button & themes).'
                    : 'Set RocType as your active input keyboard.',
              ),
              const SizedBox(height: 12),
              _NumberedStepRow(
                palette: palette,
                number: '3',
                text:
                    'Return here or switch keyboards anytime using the Globe (🌐) key.',
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await kbService.openSystemKeyboardSetup();
                    await _refreshDeviceStatus();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.inkPrimary,
                    side: BorderSide(color: palette.inkPrimary),
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.settings_rounded, size: 18),
                  label: const Text('Open Keyboard Settings'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Icon(
              _keyboardEnabled
                  ? Icons.check_circle_rounded
                  : Icons.info_outline_rounded,
              size: 18,
              color: _keyboardEnabled
                  ? RocTypeColors.statusSageGreen
                  : palette.inkSecondary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _keyboardEnabled
                    ? 'RocType Keyboard is active on your device!'
                    : 'You can also enable the keyboard later from the Keyboard tab.',
                style: RocTypeTypography.uiFooterCaption(
                  color: _keyboardEnabled
                      ? RocTypeColors.statusSageGreen
                      : palette.inkSecondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEnginesDownloadStep(RocEditorialPalette palette) {
    final pct = (_engineInstallProgress.clamp(0.0, 1.0) * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Download & Activate RocType Engines',
          style: RocTypeTypography.editorialSheetTitle(
            color: palette.inkPrimary,
          ).copyWith(fontSize: 24),
        ),
        const SizedBox(height: 6),
        Text(
          'Install the required core RocType engines below so offline Malayalam voice, noise filtering, and dialect recognition work accurately.',
          style: RocTypeTypography.uiBodyMuted(color: palette.inkSecondary),
        ),
        const SizedBox(height: 18),
        _FeatureTile(
          palette: palette,
          iconKind: RocVectorIconKind.neuralCore,
          title: 'RocType Malayalam Core Engine (131 MB)',
          subtitle: _coreEnginesReady
              ? 'Active ✓ • Offline neural Malayalam speech'
              : 'Required • Offline neural Malayalam recognition',
        ),
        const SizedBox(height: 10),
        _FeatureTile(
          palette: palette,
          iconKind: RocVectorIconKind.noiseShield,
          title: 'RocType Noise Shield Engine (2.2 MB)',
          subtitle: _coreEnginesReady
              ? 'Active ✓ • Background fan & traffic noise filter'
              : 'Required • Isolates clean voice before recognition',
        ),
        const SizedBox(height: 10),
        _FeatureTile(
          palette: palette,
          iconKind: RocVectorIconKind.dialectGlobe,
          title: 'RocType Dialect & Stutter Memory (1.4 MB)',
          subtitle: _coreEnginesReady
              ? 'Active ✓ • Regional comfort-zone speech & duplicate cleanup'
              : 'Required • Regional slang & stutter compression',
        ),
        const SizedBox(height: 16),
        if (_installingEngines) ...<Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              minHeight: 6,
              value: _engineInstallProgress.clamp(0.05, 1.0),
              color: RocTypeColors.statusSageGreen,
              backgroundColor: palette.border,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Installing & verifying RocType Core Engines… $pct%',
            style: RocTypeTypography.uiFooterCaption(
              color: palette.inkSecondary,
            ),
          ),
        ] else if (!_coreEnginesReady)
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () async {
                await RocHaptics.tapLight();
                setState(() {
                  _installingEngines = true;
                  _engineInstallProgress = 0.08;
                });
                final ok = await ref
                    .read(offlineModelManagerProvider.notifier)
                    .provisionMandatoryCoreSuite(
                      onProgress: (p, _) {
                        if (mounted) {
                          setState(() => _engineInstallProgress = p);
                        }
                      },
                    );
                if (!mounted) return;
                setState(() {
                  _installingEngines = false;
                  _coreEnginesReady = ok;
                });
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.inkPrimary,
                side: BorderSide(color: palette.inkPrimary),
                shape: const StadiumBorder(),
              ),
              child: const Text(
                'Download & Activate Required Engines',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: RocTypeColors.statusSageSurface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.check_circle_rounded,
                  color: RocTypeColors.statusSageGreen,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'All required RocType Core Engines are active and verified!',
                    style: RocTypeTypography.uiCardTitle(
                      color: RocTypeColors.statusSageGreen,
                    ).copyWith(fontSize: 13.5),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildAccountStep(RocEditorialPalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Create Your Account',
          style: RocTypeTypography.editorialSheetTitle(
            color: palette.inkPrimary,
          ).copyWith(fontSize: 25),
        ),
        const SizedBox(height: 6),
        Text(
          'Sign in to keep your RocType Pro subscription synced across devices. You can also start free right away.',
          style: RocTypeTypography.uiBodyMuted(color: palette.inkSecondary),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _nameController,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: 'Your Name',
            hintText: 'e.g. Alex Thomas',
            filled: true,
            fillColor: palette.card,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: palette.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: palette.border),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: 'Email Address',
            hintText: 'you@example.com',
            filled: true,
            fillColor: palette.card,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: palette.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: palette.border),
            ),
          ),
        ),
        if (_signInError != null) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            _signInError!,
            style: RocTypeTypography.uiFooterCaption(
              color: RocTypeColors.accentTerracotta,
            ),
          ),
        ],
        const SizedBox(height: 14),
        Center(
          child: TextButton(
            onPressed: () => _finishOnboarding(withSignIn: false),
            child: Text(
              'Continue Free Without Signing In',
              style: RocTypeTypography.uiCardTitle(color: palette.inkSecondary),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomButton(RocEditorialPalette palette) {
    final isLast = _step == _totalSteps - 1;
    final label = switch (_step) {
      0 => 'Get Started',
      1 => 'Continue',
      2 => (_micGranted && _speechGranted) ? 'Continue' : 'Skip for Now',
      3 => _keyboardEnabled ? 'Continue' : 'Continue (Remind Later)',
      4 => _coreEnginesReady ? 'Continue' : 'Continue (Remind Later)',
      _ => _emailController.text.trim().isNotEmpty
          ? 'Sign In & Start Using RocType'
          : 'Start Using RocType',
    };

    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: () {
          if (isLast) {
            final hasEmail = _emailController.text.trim().isNotEmpty;
            _finishOnboarding(withSignIn: hasEmail);
          } else {
            _nextStep();
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.ctaFill,
          foregroundColor: palette.ctaText,
          elevation: 0,
          shape: const StadiumBorder(),
        ),
        child: Text(
          label,
          style: RocTypeTypography.uiPillCta(color: palette.ctaText),
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.palette,
    required this.iconKind,
    required this.title,
    required this.subtitle,
  });

  final RocEditorialPalette palette;
  final RocVectorIconKind iconKind;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          RocVectorIconBadge(
            kind: iconKind,
            size: 36,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: RocTypeTypography.uiCardTitle(color: palette.inkPrimary),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: RocTypeTypography.uiFooterCaption(
                    color: palette.inkSecondary,
                  ).copyWith(height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageChoiceCard extends StatelessWidget {
  const _LanguageChoiceCard({
    required this.palette,
    required this.language,
    required this.selected,
    required this.badge,
    required this.onTap,
  });

  final RocEditorialPalette palette;
  final RocVoiceLanguage language;
  final bool selected;
  final String badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? palette.card : palette.subtle,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? RocTypeColors.accentTerracotta
                : palette.border,
            width: selected ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    language.displayName,
                    style: RocTypeTypography.uiCardTitle(color: palette.inkPrimary)
                        .copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    badge,
                    style: RocTypeTypography.uiFooterCaption(
                      color: selected
                          ? RocTypeColors.accentTerracotta
                          : palette.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected
                  ? RocTypeColors.accentTerracotta
                  : palette.inkMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionStatusRow extends StatelessWidget {
  const _PermissionStatusRow({
    required this.palette,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.granted,
  });

  final RocEditorialPalette palette;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool granted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            icon,
            color: granted
                ? RocTypeColors.statusSageGreen
                : RocTypeColors.accentTerracotta,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: RocTypeTypography.uiCardTitle(color: palette.inkPrimary),
                ),
                Text(
                  subtitle,
                  style: RocTypeTypography.uiFooterCaption(
                    color: palette.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            granted ? Icons.check_circle_rounded : Icons.circle_outlined,
            color: granted ? RocTypeColors.statusSageGreen : palette.inkMuted,
          ),
        ],
      ),
    );
  }
}

class _NumberedStepRow extends StatelessWidget {
  const _NumberedStepRow({
    required this.palette,
    required this.number,
    required this.text,
  });

  final RocEditorialPalette palette;
  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: RocTypeColors.ctaMatteBlack,
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: RocTypeTypography.uiBodyMuted(color: palette.inkPrimary)
                .copyWith(fontSize: 14, height: 1.4),
          ),
        ),
      ],
    );
  }
}
