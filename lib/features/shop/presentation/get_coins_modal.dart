import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/ad_service.dart';
import '../../../core/services/user_provider.dart';
import '../../../core/widgets/glossy_3d_button.dart';

class GetCoinsModal extends StatelessWidget {
  const GetCoinsModal({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.75),
      builder: (_) => const GetCoinsModal(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF39297A), Color(0xFF231852)],
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.goldLight, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Spacer(),
                const Text(
                  'COIN TREASURY',
                  style: TextStyle(
                    color: AppColors.goldLight,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: const Icon(Icons.close_rounded, color: Colors.white70, size: 26),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.cardDarkSlot,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.goldPrimary),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.monetization_on_rounded,
                      color: AppColors.goldPrimary, size: 22),
                  const SizedBox(width: 6),
                  Text(
                    'Balance: ${user.coins} Coins',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            // Free Rewarded Ad Pack
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.cardDarkSlot,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.greenLight, width: 1.5),
              ),
              child: Column(
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.play_circle_fill_rounded,
                          color: AppColors.greenLight, size: 26),
                      SizedBox(width: 8),
                      Text(
                        '+100 FREE COINS',
                        style: TextStyle(
                          color: AppColors.goldLight,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Watch a short video ad to claim instant coins',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Glossy3DButton(
                    label: 'WATCH & CLAIM',
                    style: GlossyButtonStyle.green,
                    showAdBadge: true,
                    height: 44,
                    fontSize: 15,
                    onPressed: () {
                      AdService.instance.showRewardedAd(
                        onRewardEarned: () {
                          context.read<UserProvider>().addCoins(100);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('+100 Coins added to your balance!'),
                              backgroundColor: AppColors.greenPrimary,
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // VIP Status Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF54389E), Color(0xFF34216B)],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.goldLight, width: 1.5),
              ),
              child: Row(
                children: [
                  const Icon(Icons.workspace_premium_rounded,
                      color: AppColors.goldLight, size: 36),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.isVipNoAds ? 'VIP PASS ACTIVE' : 'VIP NO-ADS + 2X COINS',
                          style: const TextStyle(
                            color: AppColors.goldLight,
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                        const Text(
                          'Remove popup ads & double every reward',
                          style: TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ],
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
