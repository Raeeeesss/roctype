import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:roc_type/core/theme/roc_type_colors.dart';
import 'package:roc_type/core/theme/roc_type_typography.dart';
import 'package:roc_type/core/widgets/roc_glass_and_icons.dart';
import 'package:roc_type/features/account/roc_account_service.dart';
import 'package:roc_type/features/paywall/roc_entitlement_service.dart';
import 'package:roc_type/features/studio/widgets/roc_editorial_widgets.dart';

/// Editorial Minimalist Subscription Paywall (`roc_type_pro` via RevenueCat, Part 6).
class EditorialPaywallScreen extends ConsumerStatefulWidget {
  const EditorialPaywallScreen({super.key});

  @override
  ConsumerState<EditorialPaywallScreen> createState() =>
      _EditorialPaywallScreenState();
}

class _EditorialPaywallScreenState
    extends ConsumerState<EditorialPaywallScreen> {
  int _selectedOfferIndex = 0;

  static const List<String> _proBenefits = <String>[
    'Unlimited Voice-to-Text across every app in Malayalam, Hindi, English & 209+ languages',
    'Full Encrypted Personal Dictionary & Voice Shortcuts',
    'All Keyboard Customization Themes, Heights & Haptic Styles',
    'Unlimited Live AI Studio Rewrite & Translation directly on the RocType Keyboard',
  ];

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);
    final account = ref.watch(rocAccountProvider);
    final entitlement = ref.watch(rocEntitlementProvider);
    final offers = entitlement.offers;
    final selectedOffer = offers.isNotEmpty
        ? offers[_selectedOfferIndex.clamp(0, offers.length - 1)]
        : null;

    return Scaffold(
      backgroundColor: palette.canvas,
      body: RocAmbientCloudBackdrop(
        child: SafeArea(
          child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            children: <Widget>[
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  onPressed: () =>
                      context.canPop() ? context.pop() : context.go('/'),
                  icon: Icon(
                    Icons.close_rounded,
                    size: 21,
                    color: palette.inkSecondary,
                  ),
                  tooltip: 'Close paywall',
                ),
              ),
              const RocTypeMark(size: 46),
              const SizedBox(height: 14),
              Text(
                'RocType Pro',
                textAlign: TextAlign.center,
                style: RocTypeTypography.editorialHeroPrompt(
                  color: palette.inkPrimary,
                ).copyWith(fontSize: 28),
              ),
              const SizedBox(height: 8),
              Text(
                'Unlimited multilingual voice dictation & faithful polishing across every app.',
                textAlign: TextAlign.center,
                style: RocTypeTypography.uiBodyMuted(
                  color: palette.inkSecondary,
                ),
              ),
              const SizedBox(height: 14),
              // Account Sync Pill (Subscriptions always tie cleanly to an account)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: palette.subtle,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    RocCustomVectorIcon(
                      kind: RocVectorIconKind.tabAccountProfile,
                      size: 16,
                      color: account.isSignedIn
                          ? RocTypeColors.statusSageGreen
                          : palette.inkPrimary,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        account.isSignedIn
                            ? 'Linked account: ${account.email}'
                            : 'Sign in required before subscribing so your Pro plan syncs across devices.',
                        style: RocTypeTypography.uiFooterCaption(
                          color: palette.inkPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Benefits Frosted Glass Card
              RocGlassContainer(
                padding: const EdgeInsets.all(16),
                borderRadius: 22,
                child: Column(
                  children: _proBenefits
                      .map(
                        (benefit) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Icon(
                                  Icons.check_circle_rounded,
                                  size: 18,
                                  color: RocTypeColors.accentTerracotta,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  benefit,
                                  style: RocTypeTypography.uiBodyMuted(
                                    color: palette.inkPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 18),

              // Dynamic StoreKit / Play Billing Plan Glass Cards
              for (var i = 0; i < offers.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: RocGlassContainer(
                    borderRadius: 22,
                    padding: const EdgeInsets.all(16),
                    highlighted: _selectedOfferIndex == i,
                    onTap: () => setState(() => _selectedOfferIndex = i),
                    child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 6,
                        children: <Widget>[
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              if (offers[i].badgeLabel != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    offers[i].badgeLabel!,
                                    style: RocTypeTypography.uiFooterCaption(
                                      color: RocTypeColors.accentTerracotta,
                                    ).copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ),
                              Text(
                                offers[i].title,
                                style: RocTypeTypography.uiCardTitle(
                                  color: palette.inkPrimary,
                                ),
                              ),
                              Text(
                                offers[i].cadenceLabel,
                                style: RocTypeTypography.uiFooterCaption(
                                  color: palette.inkSecondary,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            offers[i].priceString,
                            style: RocTypeTypography.editorialSheetTitle(
                              color: palette.inkPrimary,
                            ).copyWith(fontSize: 22),
                          ),
                        ],
                      ),
                  ),
                ),

              const SizedBox(height: 14),

              // Primary Matte Black CTA Pill (or Active Pro Status Pill)
              if (entitlement.isProActive)
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  decoration: BoxDecoration(
                    color: RocTypeColors.statusSageSurface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: RocTypeColors.statusSageGreen.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'RocType Pro Active ✓',
                      style: RocTypeTypography.uiPillCta(
                        color: RocTypeColors.statusSageGreen,
                      ),
                    ),
                  ),
                )
              else if (selectedOffer != null)
                SizedBox(
                  width: double.infinity,
                  child: Material(
                    color: palette.ctaFill,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: entitlement.isBusy
                          ? null
                          : () async {
                              var currentAccount = ref.read(rocAccountProvider);
                              if (!currentAccount.isSignedIn) {
                                final signedIn = await RocSignInSheet.show(
                                  context,
                                  subtitle:
                                      'Sign in first so your RocType Pro subscription is safely tied to your account.',
                                );
                                if (!signedIn || !context.mounted) return;
                                currentAccount = ref.read(rocAccountProvider);
                              }
                              final ok = await ref
                                  .read(rocEntitlementProvider.notifier)
                                  .purchaseOffer(
                                    selectedOffer,
                                    accountUserId: currentAccount.userId,
                                  );
                              if (ok && context.mounted) {
                                if (context.canPop()) {
                                  context.pop();
                                } else {
                                  context.go('/');
                                }
                              }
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
                              entitlement.isBusy
                                  ? 'Processing...'
                                  : (account.isSignedIn
                                      ? 'Unlock RocType Pro'
                                      : 'Sign In & Unlock RocType Pro'),
                              style: RocTypeTypography.uiPillCta(
                                color: palette.ctaText,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              if (entitlement.statusMessage != null) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  entitlement.statusMessage!,
                  textAlign: TextAlign.center,
                  style: RocTypeTypography.uiFooterCaption(
                    color: RocTypeColors.accentTerracotta,
                  ),
                ),
              ],

              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 16,
                runSpacing: 8,
                children: <Widget>[
                  TextButton(
                    onPressed: () => ref
                        .read(rocEntitlementProvider.notifier)
                        .restorePurchases(),
                    child: Text(
                      'Restore Purchases',
                      style: RocTypeTypography.uiFooterCaption(
                        color: palette.inkSecondary,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      'Privacy Policy',
                      style: RocTypeTypography.uiFooterCaption(
                        color: palette.inkMuted,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      'Terms of Use',
                      style: RocTypeTypography.uiFooterCaption(
                        color: palette.inkMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}
