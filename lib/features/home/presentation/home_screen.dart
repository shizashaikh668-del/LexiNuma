import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/user_provider.dart';
import '../../../core/widgets/glossy_3d_button.dart';
import '../../../core/widgets/top_status_bar.dart';
import '../../daily_challenge/presentation/daily_challenge_screen.dart';
import '../../math_cross/presentation/math_cross_screen.dart';
import '../../profile_settings/presentation/profile_and_settings_modals.dart';
import '../../shop/presentation/get_coins_modal.dart';
import '../../sudoku/presentation/sudoku_screen.dart';
import '../../word_connect/presentation/word_connect_screen.dart';
import '../../word_guess/presentation/word_guess_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;

  void _navigateTo(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.mainBackgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              TopStatusBar(
                onProfileTap: () => ProfileAndSettingsModals.showProfile(context),
                onCoinsTap: () => GetCoinsModal.show(context),
                onSettingsTap: () => ProfileAndSettingsModals.showSettings(context),
              ),
              Expanded(
                child: _navIndex == 0
                    ? _buildDashboardTab(user)
                    : _buildLeagueOrAwardsTab(_navIndex, user),
              ),
              _buildBottomNavBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardTab(UserProvider user) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
      child: Column(
        children: [
          ShaderMask(
            shaderCallback: (bounds) => AppColors.goldGradient.createShader(bounds),
            child: const Text(
              'LEXINUMA',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.2,
                color: Colors.white,
              ),
            ),
          ),
          const Text(
            'DAILY BRAIN TRAINING',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 16),

          // Hero Card: Daily Brain Challenge
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF473399), Color(0xFF2B1D66)],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.goldLight, width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.goldPrimary.withValues(alpha: 0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.goldPrimary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.goldLight),
                      ),
                      child: const Icon(
                        Icons.psychology_rounded,
                        color: AppColors.goldLight,
                        size: 36,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'DAILY CHALLENGE',
                            style: TextStyle(
                              color: AppColors.goldLight,
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                              letterSpacing: 0.8,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            '4-Puzzle Mix • +100 Bonus Coins',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Glossy3DButton(
                  label: 'PLAY DAILY MIX',
                  icon: Icons.play_arrow_rounded,
                  style: GlossyButtonStyle.gold,
                  height: 48,
                  fontSize: 16,
                  onPressed: () => _navigateTo(const DailyChallengeScreen()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 2x2 Puzzle Modes Grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.86,
            children: [
              _GameModeCard(
                title: 'WORD\nGUESS',
                subtitle: '5-Letter Logic',
                level: user.getModeLevel('word_guess'),
                icon: Icons.abc_rounded,
                accentColor: AppColors.orangeLight,
                buttonStyle: GlossyButtonStyle.gold,
                onTap: () => _navigateTo(const WordGuessScreen()),
              ),
              _GameModeCard(
                title: 'NUMBER\nSUDOKU',
                subtitle: 'Classic Grid',
                level: user.getModeLevel('sudoku'),
                icon: Icons.grid_4x4_rounded,
                accentColor: AppColors.cyanLight,
                buttonStyle: GlossyButtonStyle.cyan,
                onTap: () => _navigateTo(const SudokuScreen()),
              ),
              _GameModeCard(
                title: 'WORD\nCONNECT',
                subtitle: 'Letter Wheel',
                level: user.getModeLevel('word_connect'),
                icon: Icons.hub_rounded,
                accentColor: AppColors.greenLight,
                buttonStyle: GlossyButtonStyle.green,
                onTap: () => _navigateTo(const WordConnectScreen()),
              ),
              _GameModeCard(
                title: 'MATH\nCROSS',
                subtitle: 'Equation Grid',
                level: user.getModeLevel('math_cross'),
                icon: Icons.calculate_rounded,
                accentColor: const Color(0xFFE879F9),
                buttonStyle: GlossyButtonStyle.slate,
                onTap: () => _navigateTo(const MathCrossScreen()),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLeagueOrAwardsTab(int index, UserProvider user) {
    final isLeagues = index == 1;
    final leagues = [
      ('Bronze Mind', 0),
      ('Silver Scholar', 250),
      ('Gold Strategist', 750),
      ('Diamond Grandmaster', 1500),
    ];

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Icon(
            isLeagues ? Icons.leaderboard_rounded : Icons.emoji_events_rounded,
            color: AppColors.goldLight,
            size: 56,
          ),
          const SizedBox(height: 8),
          Text(
            isLeagues ? 'BRAIN LEAGUES' : 'TROPHY ROOM',
            style: const TextStyle(
              color: AppColors.goldLight,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: leagues.length,
              itemBuilder: (_, i) {
                final (name, reqXp) = leagues[i];
                final unlocked = user.xp >= reqXp;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.cardSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: unlocked ? AppColors.goldLight : AppColors.cardBorderSubtle,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        unlocked ? Icons.verified_rounded : Icons.lock_outline_rounded,
                        color: unlocked ? AppColors.greenLight : AppColors.textMuted,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          isLeagues ? name : 'Milestone #${i + 1}: $name',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      Text(
                        '$reqXp XP',
                        style: const TextStyle(
                          color: AppColors.goldLight,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.cardDarkSlot,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.cardBorderSubtle, width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            icon: Icons.home_rounded,
            label: 'Home',
            isSelected: _navIndex == 0,
            onTap: () => setState(() => _navIndex = 0),
          ),
          _NavItem(
            icon: Icons.leaderboard_rounded,
            label: 'Leagues',
            isSelected: _navIndex == 1,
            onTap: () => setState(() => _navIndex = 1),
          ),
          _NavItem(
            icon: Icons.emoji_events_rounded,
            label: 'Awards',
            isSelected: _navIndex == 2,
            onTap: () => setState(() => _navIndex = 2),
          ),
          _NavItem(
            icon: Icons.monetization_on_rounded,
            label: 'Coins',
            isSelected: false,
            onTap: () => GetCoinsModal.show(context),
          ),
        ],
      ),
    );
  }
}

class _GameModeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final int level;
  final IconData icon;
  final Color accentColor;
  final GlossyButtonStyle buttonStyle;
  final VoidCallback onTap;

  const _GameModeCard({
    required this.title,
    required this.subtitle,
    required this.level,
    required this.icon,
    required this.accentColor,
    required this.buttonStyle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: accentColor.withValues(alpha: 0.65), width: 1.6),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accentColor, size: 26),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.cardDarkSlot,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Lv.$level',
                  style: TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          Column(
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          Glossy3DButton(
            label: 'PLAY',
            style: buttonStyle,
            height: 38,
            fontSize: 13,
            onPressed: onTap,
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.cardSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: isSelected
              ? Border.all(color: AppColors.goldLight.withValues(alpha: 0.7))
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.goldLight : AppColors.textMuted,
              size: 22,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppColors.goldLight : AppColors.textMuted,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
