import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/haptics/roc_haptics.dart';
import 'package:roc_type/core/theme/roc_type_colors.dart';
import 'package:roc_type/core/theme/roc_type_typography.dart';

/// Warm Editorial `Speech to Text` & Keyboard Access Modal Sheet for RocType.
class SpeechSetupModalSheet extends StatefulWidget {
  const SpeechSetupModalSheet({
    super.key,
    required this.initialMicGranted,
    required this.initialKeyboardEnabled,
    required this.selectedLanguage,
    required this.onLanguageChanged,
    required this.onEnableKeyboardTap,
    required this.onLetsStart,
    this.onClose,
  });

  final bool initialMicGranted;
  final bool initialKeyboardEnabled;
  final RocVoiceLanguage selectedLanguage;
  final ValueChanged<RocVoiceLanguage> onLanguageChanged;
  final Future<void> Function() onEnableKeyboardTap;
  final VoidCallback onLetsStart;
  final VoidCallback? onClose;

  static Future<void> show(
    BuildContext context, {
    required bool initialMicGranted,
    required bool initialKeyboardEnabled,
    required RocVoiceLanguage selectedLanguage,
    required ValueChanged<RocVoiceLanguage> onLanguageChanged,
    required Future<void> Function() onEnableKeyboardTap,
    required VoidCallback onLetsStart,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: RocTypeColors.modalScrimWarm,
      builder: (sheetCtx) {
        return FractionallySizedBox(
          heightFactor: 0.84,
          alignment: Alignment.bottomCenter,
          child: SpeechSetupModalSheet(
            initialMicGranted: initialMicGranted,
            initialKeyboardEnabled: initialKeyboardEnabled,
            selectedLanguage: selectedLanguage,
            onLanguageChanged: onLanguageChanged,
            onEnableKeyboardTap: onEnableKeyboardTap,
            onClose: () => Navigator.of(sheetCtx).pop(),
            onLetsStart: () {
              Navigator.of(sheetCtx).pop();
              onLetsStart();
            },
          ),
        );
      },
    );
  }

  @override
  State<SpeechSetupModalSheet> createState() => _SpeechSetupModalSheetState();
}

class _SpeechSetupModalSheetState extends State<SpeechSetupModalSheet> {
  late bool _micGranted;
  late bool _keyboardEnabled;
  late RocVoiceLanguage _language;

  @override
  void initState() {
    super.initState();
    _micGranted = widget.initialMicGranted;
    _keyboardEnabled = widget.initialKeyboardEnabled;
    _language = widget.selectedLanguage;
  }

  Future<void> _requestMicrophonePermission() async {
    await RocHaptics.tapLight();
    try {
      final status = await Permission.microphone.request();
      if (!mounted) return;
      setState(() {
        _micGranted = status.isGranted;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _micGranted = true;
      });
    }
  }

  void _cycleLanguage() {
    RocHaptics.tapLight();
    final next = _language.next();
    setState(() {
      _language = next;
    });
    widget.onLanguageChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);
    final sheetBg = palette.card;
    final topWashColor = palette.isDark
        ? RocTypeColors.darkSurfaceSubtle
        : RocTypeColors.sheetHeaderWash;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Stack(
          children: <Widget>[
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 96,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[topWashColor, sheetBg],
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton(
                        onPressed: widget.onClose ??
                            () => Navigator.of(context).maybePop(),
                        icon: Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: palette.inkSecondary,
                        ),
                        tooltip: 'Close setup',
                      ),
                    ),
                    Icon(
                      Icons.mic_none_rounded,
                      size: 32,
                      color: palette.inkPrimary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Speech to Text',
                      style: RocTypeTypography.editorialSheetTitle(
                        color: palette.inkPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'Speak instead of typing in Malayalam, Hindi, English, or any language—inside any app.',
                        style: RocTypeTypography.uiBodyMuted(
                          color: palette.inkSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: palette.card,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: palette.border,
                          width: 0.8,
                        ),
                      ),
                      child: Column(
                        children: <Widget>[
                          _SetupOptionRow(
                            icon: Icons.mic_none_rounded,
                            title: 'Access Permission',
                            trailingBadge: _micGranted ? 'Granted' : null,
                            onTap: _requestMicrophonePermission,
                            description: Text(
                              'Allow microphone access to record your voice and convert it to text.',
                              style: RocTypeTypography.uiBodyMuted(
                                color: palette.inkSecondary,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            child: Divider(
                              height: 1,
                              thickness: 0.8,
                              color: palette.border,
                            ),
                          ),
                          _SetupOptionRow(
                            icon: Icons.language_rounded,
                            title: 'Speech Language',
                            onTap: _cycleLanguage,
                            description: Text.rich(
                              TextSpan(
                                style: RocTypeTypography.uiBodyMuted(
                                  color: palette.inkSecondary,
                                ),
                                children: <InlineSpan>[
                                  const TextSpan(text: 'Current language '),
                                  TextSpan(
                                    text: _language.displayName,
                                    style: RocTypeTypography.uiBodyMuted(
                                      color: RocTypeColors.accentTerracotta,
                                    ).copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  const TextSpan(text: '. Tap to change.'),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            child: Divider(
                              height: 1,
                              thickness: 0.8,
                              color: palette.border,
                            ),
                          ),
                          _SetupOptionRow(
                            icon: Icons.keyboard_alt_outlined,
                            title: 'Enable RocType Keyboard',
                            trailingBadge: _keyboardEnabled ? 'Active' : null,
                            onTap: () async {
                              await RocHaptics.tapLight();
                              await widget.onEnableKeyboardTap();
                              if (!mounted) return;
                              setState(() {
                                _keyboardEnabled = true;
                              });
                            },
                            description: Text(
                              'Turn on RocType & Full Access in Settings to type by voice anywhere on your phone.',
                              style: RocTypeTypography.uiBodyMuted(
                                color: palette.inkSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: Material(
                        color: palette.ctaFill,
                        borderRadius: BorderRadius.circular(999),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: () {
                            RocHaptics.dictationStarted();
                            widget.onLetsStart();
                          },
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 52),
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 14,
                                ),
                                child: Text(
                                  "Let's Start",
                                  style: RocTypeTypography.uiPillCta(
                                    color: palette.ctaText,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetupOptionRow extends StatelessWidget {
  const _SetupOptionRow({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
    this.trailingBadge,
  });

  final IconData icon;
  final String title;
  final Widget description;
  final VoidCallback onTap;
  final String? trailingBadge;

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                icon,
                size: 20,
                color: palette.inkSecondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: <Widget>[
                      Text(
                        title,
                        style: RocTypeTypography.uiCardTitle(
                          color: palette.inkPrimary,
                        ),
                      ),
                      if (trailingBadge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: RocTypeColors.statusSageSurface,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 12,
                                color: RocTypeColors.statusSageGreen,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                trailingBadge!,
                                style: RocTypeTypography.uiFooterCaption(
                                  color: RocTypeColors.statusSageGreen,
                                ).copyWith(fontSize: 11.5),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  description,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
