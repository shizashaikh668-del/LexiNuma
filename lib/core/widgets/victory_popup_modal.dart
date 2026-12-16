import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../services/ad_service.dart';
import '../services/user_provider.dart';
import 'glossy_3d_button.dart';

class VictoryPopupModal extends StatefulWidget {
  final int levelCompleted;
  final int coinsWon;
  final VoidCallback onNextLevel;
  final VoidCallback onHome;

  const VictoryPopupModal({
    super.key,
    required this.levelCompleted,
    this.coinsWon = 25,
    required this.onNextLevel,
    required this.onHome,
  });

  static Future<void> show(
    BuildContext context, {
    required int levelCompleted,
    int coinsWon = 25,
    required VoidCallback onNextLevel,
    required VoidCallback onHome,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.75),
      builder: (_) => VictoryPopupModal(
        levelCompleted: levelCompleted,
        coinsWon: coinsWon,
        onNextLevel: onNextLevel,
        onHome: onHome,
      ),
    );
  }

  @override
  State<VictoryPopupModal> createState() => _VictoryPopupModalState();
}

class _VictoryPopupModalState extends State<VictoryPopupModal> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _confettiController.play();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final streak = context.read<UserProvider>().streak;

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF39297A), Color(0xFF231852)],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.goldLight, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: AppColors.goldPrimary.withOpacity(0.35),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Trophy Icon
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.goldPrimary.withOpacity(0.18),
                  ),
                  child: const Icon(
                    Icons.emoji_events_rounded,
                    color: AppColors.goldLight,
                    size: 62,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'LEVEL \nCOMPLETE!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.goldLight,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 12),
                // 3 Golden Stars
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.star_rounded, color: AppColors.goldLight, size: 38),
                    Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: Icon(Icons.star_rounded, color: AppColors.goldLight, size: 46),
                    ),
                    Icon(Icons.star_rounded, color: AppColors.goldLight, size: 38),
                  ],
                ),
                const SizedBox(height: 14),
                // Reward & Streak Box
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.cardDarkSlot,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorderSubtle),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.monetization_on_rounded,
                              color: AppColors.goldPrimary, size: 28),
                          const SizedBox(width: 6),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '+',
                                style: const TextStyle(
                                  color: AppColors.goldLight,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18,
                                ),
                              ),
                              const Text(
                                'COINS',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.orangePrimary.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.orangeLight),
                        ),
                        child: Row(
                          children: [
                            Text(
                              ' Day Streak',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.local_fire_department_rounded,
                                color: AppColors.orangeLight, size: 16),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Glossy3DButton(
                  label: 'NEXT LEVEL',
                  style: GlossyButtonStyle.green,
                  showAdBadge: true,
                  onPressed: () {
                    Navigator.of(context).pop();
                    AdService.instance.maybeShowLevelInterstitial();
                    widget.onNextLevel();
                  },
                ),
                const SizedBox(height: 10),
                Glossy3DButton(
                  label: 'HOME',
                  icon: Icons.home_rounded,
                  style: GlossyButtonStyle.slate,
                  height: 44,
                  fontSize: 15,
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onHome();
                  },
                ),
              ],
            ),
          ),
        ),
        ConfettiWidget(
          confettiController: _confettiController,
          blastDirectionality: BlastDirectionality.explosive,
          shouldLoop: false,
          colors: const [
            AppColors.goldLight,
            AppColors.greenLight,
            AppColors.cyanLight,
            AppColors.orangeLight,
          ],
        ),
      ],
    );
  }
}
