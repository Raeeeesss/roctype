import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/haptics/roc_haptics.dart';
import 'package:roc_type/core/theme/roc_type_colors.dart';
import 'package:roc_type/core/theme/roc_type_typography.dart';
import 'package:roc_type/core/widgets/roc_glass_and_icons.dart';
import 'package:roc_type/features/keyboard_bridge/roc_share_and_keyboard_service.dart';
import 'package:roc_type/features/settings/keyboard_preferences.dart';
import 'package:roc_type/features/studio/widgets/roc_editorial_widgets.dart';
import 'package:roc_type/features/voice_engine/roc_voice_capture_engine.dart';

/// Focused **Keyboard** Tab (`RocType`):
/// - Clean Keyboard Activation Status & Settings Shortcut
/// - Live In-App Keyboard Test Box (tap to test RocType Keyboard right here)
/// - Ergonomic Keyboard Customization (Height, Theme, Number Row, Haptics,
///   Auto-Cap, Double-Space Period, Grammar Cleanup) synced live to iOS & Android.
class HomeStudioScreen extends ConsumerStatefulWidget {
  const HomeStudioScreen({
    super.key,
    this.embeddedInTab = false,
  });

  final bool embeddedInTab;

  @override
  ConsumerState<HomeStudioScreen> createState() => _HomeStudioScreenState();
}

class _HomeStudioScreenState extends ConsumerState<HomeStudioScreen>
    with WidgetsBindingObserver {
  bool _micGranted = false;
  bool _speechGranted = false;
  bool _keyboardEnabled = false;
  bool _playgroundFocused = false;
  final TextEditingController _playgroundController = TextEditingController();
  final FocusNode _playgroundFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _playgroundFocusNode.addListener(() {
      if (mounted) {
        setState(() => _playgroundFocused = _playgroundFocusNode.hasFocus);
      }
      if (_playgroundFocusNode.hasFocus) {
        Future<void>.delayed(const Duration(milliseconds: 700), () {
          if (mounted) _refreshStatus();
        });
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshStatus();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _playgroundFocusNode.dispose();
    _playgroundController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshStatus();
    }
  }

  Future<void> _refreshStatus() async {
    final voice = ref.read(rocVoiceCaptureEngineProvider);
    final kbService = ref.read(rocShareAndKeyboardServiceProvider);
    var mic = false;
    var speech = false;
    var kb = false;
    try {
      final perms = await voice.checkPermissions();
      mic = perms.microphoneGranted;
      speech = perms.speechRecognitionGranted;
      kb = await kbService.isRocKeyboardEnabled();
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _micGranted = mic;
      _speechGranted = speech;
      _keyboardEnabled = kb;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);
    final prefs = ref.watch(keyboardPreferencesProvider);
    final prefsNotifier = ref.read(keyboardPreferencesProvider.notifier);
    final kbService = ref.watch(rocShareAndKeyboardServiceProvider);
    final isIos = !kIsWeb && Platform.isIOS;

    return Scaffold(
      backgroundColor: palette.canvas,
      body: RocAmbientCloudBackdrop(
        child: SafeArea(
          bottom: !widget.embeddedInTab,
          child: Column(
            children: <Widget>[
            // Clean Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 12, 4),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Row(
                  children: <Widget>[
                    const RocTypeMark(size: 26),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'RocType Keyboard',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RocTypeTypography.editorialSheetTitle(
                          color: palette.inkPrimary,
                        ).copyWith(fontSize: 21),
                      ),
                    ),
                    if (_keyboardEnabled)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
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
                              size: 14,
                              color: RocTypeColors.statusSageGreen,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Active',
                              style: RocTypeTypography.uiFooterCaption(
                                color: RocTypeColors.statusSageGreen,
                              ).copyWith(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // Card 1: Compact System Keyboard Status
                    _SectionCard(
                      palette: palette,
                      iconKind: RocVectorIconKind.keyboardDeck,
                      title: 'Keyboard & Voice Access',
                      subtitle: _keyboardEnabled
                          ? 'RocType Keyboard is active! Use the sculpted glass deck on your keyboard for Language, Translate, AI Studio, and Speak.'
                          : (isIos
                              ? 'Open Settings → Keyboards → Enable RocType & Allow Full Access, then tap the test box below once.'
                              : 'Enable RocType in System Languages & Input Settings.'),
                      child: Column(
                        children: <Widget>[
                          _StatusRow(
                            palette: palette,
                            label: 'RocType Keyboard',
                            ready: _keyboardEnabled,
                            actionLabel: _keyboardEnabled ? 'Settings' : 'Enable',
                            onTap: () async {
                              await kbService.openSystemKeyboardSetup();
                              await _refreshStatus();
                            },
                          ),
                          const SizedBox(height: 8),
                          _StatusRow(
                            palette: palette,
                            label: 'Voice & Speech Access',
                            ready: _micGranted && _speechGranted,
                            actionLabel:
                                (_micGranted && _speechGranted) ? 'Ready' : 'Allow',
                            onTap: () async {
                              await RocHaptics.tapLight();
                              final res = await ref
                                  .read(rocVoiceCaptureEngineProvider)
                                  .requestPermissions();
                              if (!mounted) return;
                              setState(() {
                                _micGranted = res.microphoneGranted;
                                _speechGranted = res.speechRecognitionGranted;
                              });
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Card 2: Live Keyboard Test Box + Sculpted Glass Deck Preview
                    _SectionCard(
                      palette: palette,
                      iconKind: RocVectorIconKind.smartSpark,
                      title: 'Try Your Keyboard Here',
                      subtitle:
                          'Tap below, switch to RocType with 🌐, and test 176+ languages, Translate, AI Pro, or Speak.',
                      trailingAction: _playgroundFocused
                          ? TextButton.icon(
                              onPressed: () {
                                _playgroundFocusNode.unfocus();
                                FocusManager.instance.primaryFocus?.unfocus();
                              },
                              icon: const Icon(
                                Icons.keyboard_hide_rounded,
                                size: 16,
                              ),
                              label: const Text('Done'),
                            )
                          : null,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _KeyboardGlassDeckMiniPreview(palette: palette),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _playgroundController,
                            focusNode: _playgroundFocusNode,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _playgroundFocusNode.unfocus(),
                            minLines: 2,
                            maxLines: 4,
                            style: RocTypeTypography.uiCardTitle(
                              color: palette.inkPrimary,
                            ).copyWith(fontWeight: FontWeight.w400),
                            decoration: InputDecoration(
                              hintText: 'Tap here to open RocType Keyboard…',
                              hintStyle: RocTypeTypography.uiBodyMuted(
                                color: palette.inkMuted,
                              ),
                              filled: true,
                              fillColor: palette.subtle.withValues(alpha: 0.85),
                              contentPadding: const EdgeInsets.all(14),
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
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Card 3: Keyboard Customization (Synced Live to iOS/Android)
                    _SectionCard(
                      palette: palette,
                      iconKind: RocVectorIconKind.neuralCore,
                      title: 'Customize Keyboard',
                      subtitle:
                          'Changes sync immediately to your RocType system keyboard.',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Keyboard Height',
                            style: RocTypeTypography.uiFooterCaption(
                              color: palette.inkSecondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: RocKeyboardHeight.values.map((h) {
                              final selected = prefs.height == h;
                              return ChoiceChip(
                                label: Text(h.label),
                                selected: selected,
                                showCheckmark: false,
                                selectedColor: palette.ctaFill,
                                backgroundColor: palette.subtle,
                                labelStyle: RocTypeTypography.uiFooterCaption(
                                  color: selected
                                      ? palette.ctaText
                                      : palette.inkPrimary,
                                ).copyWith(fontWeight: FontWeight.w600),
                                onSelected: (_) {
                                  RocHaptics.tapLight();
                                  prefsNotifier.setHeight(h);
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Keyboard Theme',
                            style: RocTypeTypography.uiFooterCaption(
                              color: palette.inkSecondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: RocKeyboardThemeChoice.values.map((t) {
                              final selected = prefs.theme == t;
                              return ChoiceChip(
                                label: Text(t.label),
                                selected: selected,
                                showCheckmark: false,
                                selectedColor: palette.ctaFill,
                                backgroundColor: palette.subtle,
                                labelStyle: RocTypeTypography.uiFooterCaption(
                                  color: selected
                                      ? palette.ctaText
                                      : palette.inkPrimary,
                                ).copyWith(fontWeight: FontWeight.w600),
                                onSelected: (_) {
                                  RocHaptics.tapLight();
                                  prefsNotifier.setTheme(t);
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 8),
                          Divider(color: palette.border),
                          _ToggleRow(
                            palette: palette,
                            title: 'Dedicated Number Row (1–0)',
                            value: prefs.showNumberRow,
                            onChanged: prefsNotifier.setShowNumberRow,
                          ),
                          _ToggleRow(
                            palette: palette,
                            title: 'Haptic Key Feedback',
                            value: prefs.hapticKeyClick,
                            onChanged: prefsNotifier.setHapticKeyClick,
                          ),
                          _ToggleRow(
                            palette: palette,
                            title: 'Auto-Capitalize Sentences',
                            value: prefs.autoCapitalize,
                            onChanged: prefsNotifier.setAutoCapitalize,
                          ),
                          _ToggleRow(
                            palette: palette,
                            title: 'Double-Space for Period',
                            value: prefs.doubleSpacePeriod,
                            onChanged: prefsNotifier.setDoubleSpacePeriod,
                          ),
                          _ToggleRow(
                            palette: palette,
                            title: 'Clean English Grammar (No Added Words)',
                            value: prefs.polishEnglishGrammar,
                            onChanged: prefsNotifier.setPolishEnglishGrammar,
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

class _KeyboardGlassDeckMiniPreview extends StatelessWidget {
  const _KeyboardGlassDeckMiniPreview({required this.palette});

  final RocEditorialPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            RocTypeColors.accentTerracotta.withValues(alpha: 0.11),
            palette.subtle.withValues(alpha: 0.90),
          ],
        ),
        border: Border.all(
          color: RocTypeColors.accentTerracotta.withValues(alpha: 0.25),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: <Widget>[
            _MiniKbBadge(
              palette: palette,
              iconKind: RocVectorIconKind.dialectGlobe,
              label: '176+ Lang',
            ),
            const SizedBox(width: 6),
            _MiniKbBadge(
              palette: palette,
              iconKind: RocVectorIconKind.translateBridge,
              label: 'Translate',
            ),
            const SizedBox(width: 6),
            _MiniKbBadge(
              palette: palette,
              iconKind: RocVectorIconKind.smartSpark,
              label: 'AI Studio',
              accentFilled: true,
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: RocTypeColors.ctaMatteBlack,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.mic_rounded,
                    size: 12,
                    color: RocTypeColors.accentTerracotta,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Speak',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniKbBadge extends StatelessWidget {
  const _MiniKbBadge({
    required this.palette,
    required this.iconKind,
    required this.label,
    this.accentFilled = false,
  });

  final RocEditorialPalette palette;
  final RocVectorIconKind iconKind;
  final String label;
  final bool accentFilled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        gradient: accentFilled
            ? const LinearGradient(
                colors: <Color>[
                  Color(0xFFE68768),
                  RocTypeColors.accentTerracotta,
                ],
              )
            : null,
        color: accentFilled ? null : palette.card.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: accentFilled
              ? RocTypeColors.accentTerracotta
              : palette.border,
          width: 0.7,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          RocCustomVectorIcon(
            kind: iconKind,
            size: 11.5,
            color: accentFilled
                ? Colors.white
                : RocTypeColors.accentTerracotta,
          ),
          const SizedBox(width: 4.5),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: accentFilled ? Colors.white : palette.inkPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.palette,
    required this.iconKind,
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailingAction,
  });

  final RocEditorialPalette palette;
  final RocVectorIconKind iconKind;
  final String title;
  final String subtitle;
  final Widget child;
  final Widget? trailingAction;

  @override
  Widget build(BuildContext context) {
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
                ?trailingAction,
              ],
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              style: RocTypeTypography.uiFooterCaption(
                color: palette.inkSecondary,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.palette,
    required this.label,
    required this.ready,
    required this.actionLabel,
    required this.onTap,
  });

  final RocEditorialPalette palette;
  final String label;
  final bool ready;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            ready ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 20,
            color: ready
                ? RocTypeColors.statusSageGreen
                : RocTypeColors.accentTerracotta,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: RocTypeTypography.uiCardTitle(color: palette.inkPrimary)
                  .copyWith(fontSize: 14),
            ),
          ),
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              actionLabel,
              style: RocTypeTypography.uiFooterCaption(
                color: ready
                    ? RocTypeColors.statusSageGreen
                    : RocTypeColors.accentTerracotta,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.palette,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final RocEditorialPalette palette;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: Text(
        title,
        style: RocTypeTypography.uiBodyMuted(color: palette.inkPrimary),
      ),
      value: value,
      onChanged: (v) {
        RocHaptics.tapLight();
        onChanged(v);
      },
    );
  }
}
