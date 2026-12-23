import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roc_type/core/haptics/roc_haptics.dart';
import 'package:roc_type/core/theme/roc_type_colors.dart';
import 'package:roc_type/core/theme/roc_type_typography.dart';
import 'package:roc_type/core/widgets/roc_glass_and_icons.dart';
import 'package:roc_type/features/assistant_bot/roc_assistant_bot.dart';
import 'package:roc_type/features/memory_engine/roc_memory_screen.dart';
import 'package:roc_type/features/onboarding/roc_setup_reminder_banner.dart';
import 'package:roc_type/features/settings/settings_screen.dart';
import 'package:roc_type/features/studio/home_studio_screen.dart';
import 'package:roc_type/features/studio/live_dictation_screen.dart';
import 'package:roc_type/features/templates/ai_templates_screen.dart';

/// Structured 5-Tab Clean Apple-Editorial Shell for **RocType**:
/// - Custom Apple-HIG Vector Navigation Icons (`Voice`, `Templates` Compose Nib,
///   `Keyboard`, `Dictionary`, `Account`) — zero stock Android Material icons!
/// - Periodic Top `RocSetupReminderBanner` when permissions/keyboard/engines are pending
/// - Floating Bottom `RocOriginalBotOrb` on-device AI Assistant
class RocMainShell extends ConsumerStatefulWidget {
  const RocMainShell({
    super.key,
    this.initialTabIndex = 0,
  });

  final int initialTabIndex;

  @override
  ConsumerState<RocMainShell> createState() => _RocMainShellState();
}

class _RocMainShellState extends ConsumerState<RocMainShell> {
  late int _selectedTab;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTabIndex.clamp(0, 4);
  }

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 80;
    final botBottomOffset = _selectedTab == 0 ? 150.0 : 18.0;
    final isHeadlessTest =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');

    final navBarBox = Container(
      decoration: BoxDecoration(
        color: palette.card.withValues(
          alpha: palette.isDark ? 0.90 : 0.94,
        ),
        border: Border(
          top: BorderSide(
            color: palette.border,
            width: 0.85,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: <Widget>[
              _NavTabItem(
                label: 'Voice',
                iconKind: RocVectorIconKind.tabVoiceMic,
                selected: _selectedTab == 0,
                palette: palette,
                onTap: () => _selectTab(0),
              ),
              _NavTabItem(
                label: 'Templates',
                iconKind: RocVectorIconKind.tabTemplatesCompose,
                selected: _selectedTab == 1,
                palette: palette,
                onTap: () => _selectTab(1),
              ),
              _NavTabItem(
                label: 'Keyboard',
                iconKind: RocVectorIconKind.tabKeyboardGrid,
                selected: _selectedTab == 2,
                palette: palette,
                onTap: () => _selectTab(2),
              ),
              _NavTabItem(
                label: 'Dictionary',
                iconKind: RocVectorIconKind.tabDictionaryBook,
                selected: _selectedTab == 3,
                palette: palette,
                onTap: () => _selectTab(3),
              ),
              _NavTabItem(
                label: 'Account',
                iconKind: RocVectorIconKind.tabAccountProfile,
                selected: _selectedTab == 4,
                palette: palette,
                onTap: () => _selectTab(4),
              ),
            ],
          ),
        ),
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: palette.canvas,
        body: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            IndexedStack(
              index: _selectedTab,
              children: const <Widget>[
                LiveDictationScreen(embeddedInTab: true),
                AiTemplatesScreen(embeddedInTab: true),
                HomeStudioScreen(embeddedInTab: true),
                RocMemoryScreen(embeddedInTab: true),
                SettingsAndModelsScreen(embeddedInTab: true),
              ],
            ),
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: RocSetupReminderBanner(),
            ),
            if (!keyboardOpen)
              Positioned(
                right: 16,
                bottom: botBottomOffset,
                child: RocOriginalBotOrb(
                  size: 48,
                  onTap: () => RocAssistantChatSheet.show(context),
                ),
              ),
          ],
        ),
        bottomNavigationBar: isHeadlessTest
            ? navBarBox
            : ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: navBarBox,
                ),
              ),
      ),
    );
  }

  void _selectTab(int idx) {
    if (_selectedTab == idx) return;
    FocusManager.instance.primaryFocus?.unfocus();
    RocHaptics.tapLight();
    setState(() => _selectedTab = idx);
  }
}

class _NavTabItem extends StatelessWidget {
  const _NavTabItem({
    required this.label,
    required this.iconKind,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final RocVectorIconKind iconKind;
  final bool selected;
  final RocEditorialPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? palette.inkPrimary : palette.inkMuted;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              RocCustomVectorIcon(
                kind: iconKind,
                size: 21,
                color: color,
                filled: selected,
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: RocTypeTypography.uiFooterCaption(color: color)
                      .copyWith(
                    fontSize: 10.5,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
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
