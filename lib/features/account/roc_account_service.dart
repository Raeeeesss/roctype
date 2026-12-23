import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roc_type/core/haptics/roc_haptics.dart';
import 'package:roc_type/core/theme/roc_type_colors.dart';
import 'package:roc_type/core/theme/roc_type_typography.dart';
import 'package:roc_type/features/studio/widgets/roc_editorial_widgets.dart';

/// Authenticated User Account & Onboarding State for **RocType**.
final class RocAccountState {
  const RocAccountState({
    this.isLoaded = false,
    this.hasCompletedOnboarding = false,
    this.userId,
    this.displayName,
    this.email,
    this.authProvider,
  });

  final bool isLoaded;
  final bool hasCompletedOnboarding;
  final String? userId;
  final String? displayName;
  final String? email;
  final String? authProvider;

  bool get isSignedIn =>
      userId != null &&
      userId!.isNotEmpty &&
      email != null &&
      email!.isNotEmpty;

  RocAccountState copyWith({
    bool? isLoaded,
    bool? hasCompletedOnboarding,
    String? userId,
    String? displayName,
    String? email,
    String? authProvider,
    bool clearUser = false,
  }) {
    return RocAccountState(
      isLoaded: isLoaded ?? this.isLoaded,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      userId: clearUser ? null : (userId ?? this.userId),
      displayName: clearUser ? null : (displayName ?? this.displayName),
      email: clearUser ? null : (email ?? this.email),
      authProvider: clearUser ? null : (authProvider ?? this.authProvider),
    );
  }
}

class RocAccountNotifier extends Notifier<RocAccountState> {
  static const String _keyOnboardingDone = 'roctype_onboarding_done_v1';
  static const String _keyAccountJson = 'roctype_account_profile_v1';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  RocAccountState build() => const RocAccountState();

  Future<void> load() async {
    if (state.isLoaded) return;
    var onboardingDone = false;
    String? userId;
    String? name;
    String? email;
    String? provider;

    try {
      final doneVal = await _storage.read(key: _keyOnboardingDone);
      onboardingDone = doneVal == 'true';

      final profileRaw = await _storage.read(key: _keyAccountJson);
      if (profileRaw != null && profileRaw.isNotEmpty) {
        final decoded = jsonDecode(profileRaw) as Map<String, dynamic>;
        userId = decoded['userId'] as String?;
        name = decoded['displayName'] as String?;
        email = decoded['email'] as String?;
        provider = decoded['authProvider'] as String?;
      }
    } catch (_) {
      // Safe fallback in test VM or first launch
    }

    state = RocAccountState(
      isLoaded: true,
      hasCompletedOnboarding: onboardingDone,
      userId: userId,
      displayName: name,
      email: email,
      authProvider: provider,
    );
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(isLoaded: true, hasCompletedOnboarding: true);
    try {
      await _storage.write(key: _keyOnboardingDone, value: 'true');
    } catch (_) {}
  }

  Future<void> resetOnboarding() async {
    state = state.copyWith(isLoaded: true, hasCompletedOnboarding: false);
    try {
      await _storage.write(key: _keyOnboardingDone, value: 'false');
    } catch (_) {}
  }

  Future<void> signInWithEmail({
    required String displayName,
    required String email,
    String provider = 'email',
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final cleanName = displayName.trim().isNotEmpty
        ? displayName.trim()
        : normalizedEmail.split('@').first;
    final userId =
        'roc_${sha256.convert(utf8.encode(normalizedEmail)).toString().substring(0, 16)}';

    state = state.copyWith(
      isLoaded: true,
      userId: userId,
      displayName: cleanName,
      email: normalizedEmail,
      authProvider: provider,
    );

    try {
      await _storage.write(
        key: _keyAccountJson,
        value: jsonEncode(<String, dynamic>{
          'userId': userId,
          'displayName': cleanName,
          'email': normalizedEmail,
          'authProvider': provider,
        }),
      );
    } catch (_) {}
  }

  Future<void> signOut() async {
    state = state.copyWith(clearUser: true);
    try {
      await _storage.delete(key: _keyAccountJson);
    } catch (_) {}
  }
}

final rocAccountProvider =
    NotifierProvider<RocAccountNotifier, RocAccountState>(
  RocAccountNotifier.new,
);

/// Clean Modal Sign-In Sheet shown from the Account tab or right before
/// unlocking **RocType Pro** so subscriptions are always tied to an account.
class RocSignInSheet extends ConsumerStatefulWidget {
  const RocSignInSheet({
    super.key,
    this.subtitle =
        'Sign in to link your RocType Pro subscription and sync your license across devices.',
  });

  final String subtitle;

  static Future<bool> show(
    BuildContext context, {
    String? subtitle,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => RocSignInSheet(
        subtitle: subtitle ??
            'Sign in to link your RocType Pro subscription and sync your license across devices.',
      ),
    );
    return result ?? false;
  }

  @override
  ConsumerState<RocSignInSheet> createState() => _RocSignInSheetState();
}

class _RocSignInSheetState extends ConsumerState<RocSignInSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  String? _errorText;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submitEmail() async {
    final email = _emailController.text.trim();
    if (!email.contains('@') || !email.contains('.')) {
      setState(() {
        _errorText = 'Please enter a valid email address.';
      });
      return;
    }

    setState(() {
      _errorText = null;
      _isSubmitting = true;
    });

    await RocHaptics.polishCompleted();
    await ref.read(rocAccountProvider.notifier).signInWithEmail(
          displayName: _nameController.text.trim(),
          email: email,
          provider: 'email',
        );

    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 26),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const RocTypeMark(size: 28),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Sign in to RocType',
                        style: RocTypeTypography.editorialSheetTitle(
                          color: palette.inkPrimary,
                        ).copyWith(fontSize: 20),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      icon: Icon(
                        Icons.close_rounded,
                        color: palette.inkSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  widget.subtitle,
                  style: RocTypeTypography.uiBodyMuted(
                    color: palette.inkSecondary,
                  ).copyWith(height: 1.45),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Your Name',
                    hintText: 'e.g. Alex Thomas',
                    filled: true,
                    fillColor: palette.subtle,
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
                const SizedBox(height: 10),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submitEmail(),
                  decoration: InputDecoration(
                    labelText: 'Email Address',
                    hintText: 'you@example.com',
                    filled: true,
                    fillColor: palette.subtle,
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
                if (_errorText != null) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    _errorText!,
                    style: RocTypeTypography.uiFooterCaption(
                      color: RocTypeColors.accentTerracotta,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitEmail,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: palette.ctaFill,
                      foregroundColor: palette.ctaText,
                      elevation: 0,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      _isSubmitting ? 'Signing in…' : 'Continue',
                      style: RocTypeTypography.uiPillCta(color: palette.ctaText),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
