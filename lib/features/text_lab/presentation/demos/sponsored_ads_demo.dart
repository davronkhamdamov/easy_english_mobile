import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../../../core/ads/admob_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../design_system/components/badge/ds_badge.dart';
import '../../../../design_system/components/button/ds_button.dart';

mixin SponsoredAdsDemo<T extends StatefulWidget> on State<T> {
  Widget buildSponsoredAdsDemo(bool isDark) {
    if (!AdMobService.isSupported) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Live Google AdMob Banner
        const AdMobBannerWidget(adSize: AdSize.banner),
        const SizedBox(height: 12),

        // 2. Google AdMob Formats & Test Actions
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurfaceVariant
                : AppColors.lightSurfaceVariant,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.monetization_on_rounded,
                        size: 18,
                        color: AppColors.accentGreenDark,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Google AdMob Ads (${AdMobService.useTestAds ? "Test Mode" : "Live"})',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                        ),
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () {
                      setState(() {
                        AdMobService.useTestAds = !AdMobService.useTestAds;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AdMobService.useTestAds
                                ? 'Switched to Google Sample Test Ads (100% fill rate)'
                                : 'Switched to your Real Production Ad Unit (ca-app-pub-3040613611393529/9398408010)',
                          ),
                          duration: const Duration(seconds: 2),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: DSBadge(
                      label: AdMobService.useTestAds
                          ? 'TEST ADS (ACTIVE)'
                          : 'LIVE PRODUCTION',
                      variant: AdMobService.useTestAds
                          ? DSBadgeVariant.warning
                          : DSBadgeVariant.success,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Test all Google ad formats. Rewarded ads give users in-app rewards when completed.',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  // Rewarded Video Action
                  DSButton(
                    text: 'Rewarded Video (+5 Credits)',
                    variant: DSButtonVariant.primary,
                    size: DSButtonSize.sm,
                    leftIcon: const Icon(
                      Icons.video_collection_rounded,
                      size: 14,
                    ),
                    onPressed: () {
                      AdMobService.showRewardedAd(
                        onUserEarnedReward: (reward) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '🎉 Earned +${reward.amount} ${reward.type} for watching video ad!',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              backgroundColor: AppColors.success,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      );
                    },
                  ),
                  // Interstitial Ad Action
                  DSButton(
                    text: 'Interstitial Ad',
                    variant: DSButtonVariant.outline,
                    size: DSButtonSize.sm,
                    leftIcon: const Icon(Icons.fullscreen_rounded, size: 14),
                    onPressed: () {
                      AdMobService.showInterstitialAd(
                        onAdClosed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Interstitial Ad closed.'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      );
                    },
                  ),
                  // App Open Ad Action
                  DSButton(
                    text: 'App Open Ad',
                    variant: DSButtonVariant.outline,
                    size: DSButtonSize.sm,
                    leftIcon: const Icon(
                      Icons.open_in_browser_rounded,
                      size: 14,
                    ),
                    onPressed: () {
                      AdMobService.showAppOpenAd(
                        onAdClosed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('App Open Ad closed.'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      );
                    },
                  ),
                  // Rewarded Interstitial Action
                  DSButton(
                    text: 'Rewarded Interstitial',
                    variant: DSButtonVariant.outline,
                    size: DSButtonSize.sm,
                    leftIcon: const Icon(Icons.card_giftcard_rounded, size: 14),
                    onPressed: () {
                      AdMobService.showRewardedInterstitialAd(
                        onUserEarnedReward: (reward) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '🎉 Earned +${reward.amount} ${reward.type} from Rewarded Interstitial!',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              backgroundColor: AppColors.success,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
