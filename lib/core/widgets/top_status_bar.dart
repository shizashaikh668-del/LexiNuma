import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../services/user_provider.dart';

class TopStatusBar extends StatelessWidget {
  final String? centerTitle;
  final VoidCallback? onBack;
  final VoidCallback? onProfileTap;
  final VoidCallback? onCoinsTap;
  final VoidCallback? onSettingsTap;

  const TopStatusBar({
    super.key,
    this.centerTitle,
    this.onBack,
    this.onProfileTap,
    this.onCoinsTap,
    this.onSettingsTap,
  });

  static const List<IconData> avatarIcons = [
    Icons.face_retouching_natural,
    Icons.headset_mic_rounded,
    Icons.smart_toy_rounded,
    Icons.school_rounded,
    Icons.pets_rounded,
    Icons.bolt_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Left: Back Button OR Profile Avatar
          if (onBack != null)
            _CircleActionButton(
              icon: Icons.arrow_back_ios_new_rounded,
              onTap: onBack!,
            )
          else
            GestureDetector(
              onTap: onProfileTap,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.bottomCenter,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.cardSurface,
                      border: Border.all(color: AppColors.goldLight, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.goldPrimary.withOpacity(0.3),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Icon(
                      avatarIcons[user.avatarIndex % avatarIcons.length],
                      color: AppColors.goldLight,
                      size: 24,
                    ),
                  ),
                  Positioned(
                    bottom: -6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: AppColors.cardDarkSlot,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.goldLight, width: 1),
                      ),
                      child: Text(
                        'Lv.',
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          const Spacer(),

          // Center: Level Pill OR Streak Pill
          if (centerTitle != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3E2D87), Color(0xFF281D56)],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.goldLight, width: 1.5),
              ),
              child: Text(
                centerTitle!,
                style: const TextStyle(
                  color: AppColors.goldLight,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  letterSpacing: 0.8,
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.cardDarkSlot,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.orangeLight, width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    ' Day Streak',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.local_fire_department_rounded,
                    color: AppColors.orangeLight,
                    size: 16,
                  ),
                ],
              ),
            ),

          const Spacer(),

          // Right: Coins Pill + Settings Gear
          GestureDetector(
            onTap: onCoinsTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.cardDarkSlot,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.goldPrimary, width: 1.4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.monetization_on_rounded,
                      color: AppColors.goldPrimary, size: 18),
                  const SizedBox(width: 5),
                  Text(
                    '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          _CircleActionButton(
            icon: Icons.settings_rounded,
            onTap: onSettingsTap ?? () {},
          ),
        ],
      ),
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleActionButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.cardSurface,
          border: Border.all(color: AppColors.cardBorderSubtle, width: 1.5),
        ),
        child: Icon(icon, color: AppColors.textSecondary, size: 20),
      ),
    );
  }
}
