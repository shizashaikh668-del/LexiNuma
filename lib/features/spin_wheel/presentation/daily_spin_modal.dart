import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/ad_service.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/services/user_provider.dart';
import '../../../core/widgets/glossy_3d_button.dart';

class DailySpinModal extends StatefulWidget {
  const DailySpinModal({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.78),
      builder: (_) => const DailySpinModal(),
    );
  }

  @override
  State<DailySpinModal> createState() => _DailySpinModalState();
}

class _SpinSlice {
  final String label;
  final int coins;
  final int xp;
  final Color color;

  const _SpinSlice({
    required this.label,
    required this.coins,
    this.xp = 0,
    required this.color,
  });
}

class _DailySpinModalState extends State<DailySpinModal>
    with SingleTickerProviderStateMixin {
  static const List<_SpinSlice> _slices = [
    _SpinSlice(label: '50 COINS', coins: 50, color: Color(0xFF0284C7)),
    _SpinSlice(label: '200 JACKPOT', coins: 200, color: Color(0xFFF59E0B)),
    _SpinSlice(label: '30 COINS', coins: 30, color: Color(0xFF22C55E)),
    _SpinSlice(label: '100 XP', coins: 0, xp: 100, color: Color(0xFF7C3AED)),
    _SpinSlice(label: '75 COINS', coins: 75, color: Color(0xFFEA580C)),
    _SpinSlice(label: '150 COINS', coins: 150, color: Color(0xFFDB2777)),
    _SpinSlice(label: '40 COINS', coins: 40, color: Color(0xFF0D9488)),
    _SpinSlice(label: '100 COINS', coins: 100, color: Color(0xFF4F46E5)),
  ];

  late AnimationController _controller;
  late ConfettiController _confettiController;
  double _currentAngle = 0.0;
  double _startAngle = 0.0;
  double _endAngle = 0.0;
  int _lastTickIndex = -1;
  bool _isSpinning = false;
  String? _lastRewardText;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..addListener(() {
        final t = Curves.easeOutCubic.transform(_controller.value);
        setState(() {
          _currentAngle = _startAngle + (_endAngle - _startAngle) * t;
        });
        final tickIdx = ((_currentAngle / (2 * pi)) * _slices.length).floor();
        if (tickIdx != _lastTickIndex) {
          _lastTickIndex = tickIdx;
          FeedbackService.wheelTick();
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _spinWheel({required bool isFreeSpin}) {
    if (_isSpinning) return;
    final rng = Random();
    final targetIndex = rng.nextInt(_slices.length);
    final sliceAngle = (2 * pi) / _slices.length;

    final sliceCenter = (targetIndex + 0.5) * sliceAngle;
    final desiredFinalMod = (2 * pi - sliceCenter) % (2 * pi);
    final currentMod = _currentAngle % (2 * pi);
    final delta = (desiredFinalMod - currentMod + 2 * pi) % (2 * pi);

    _startAngle = _currentAngle;
    _endAngle = _currentAngle + (6 * 2 * pi) + delta;
    _isSpinning = true;
    _lastRewardText = null;

    if (isFreeSpin) {
      context.read<UserProvider>().markDailySpinUsed();
    }

    _controller.reset();
    _controller.forward().then((_) {
      if (!mounted) return;
      final won = _slices[targetIndex];
      final user = context.read<UserProvider>();
      if (won.coins > 0) user.addCoins(won.coins);
      if (won.xp > 0) user.addXp(won.xp);

      FeedbackService.success();
      _confettiController.play();
      setState(() {
        _isSpinning = false;
        _lastRewardText = 'You won ${won.label}!';
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    final freeAvailable = user.canFreeSpinToday;

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Dialog(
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
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.goldLight, width: 2.2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Spacer(),
                    const Text(
                      'LUCKY WHEEL',
                      style: TextStyle(
                        color: AppColors.goldLight,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Icon(Icons.close_rounded,
                          color: Colors.white70, size: 26),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: 260,
                  height: 274,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        top: 14,
                        child: Container(
                          width: 252,
                          height: 252,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppColors.goldLight, width: 5),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AppColors.goldPrimary.withValues(alpha: 0.35),
                                blurRadius: 18,
                              ),
                            ],
                          ),
                          child: Transform.rotate(
                            angle: _currentAngle,
                            child: CustomPaint(
                              painter: _WheelPainter(slices: _slices),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 114,
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.goldGradient,
                            border: Border.all(color: Colors.white, width: 2.5),
                          ),
                          child: const Icon(Icons.star_rounded,
                              color: Colors.white, size: 28),
                        ),
                      ),
                      const Positioned(
                        top: 0,
                        child: Icon(
                          Icons.arrow_drop_down_rounded,
                          color: AppColors.goldLight,
                          size: 46,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (_lastRewardText != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.greenPrimary.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.greenLight),
                    ),
                    child: Text(
                      _lastRewardText!,
                      style: const TextStyle(
                        color: AppColors.goldLight,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ),
                if (freeAvailable)
                  Glossy3DButton(
                    label: _isSpinning ? 'SPINNING...' : 'FREE DAILY SPIN',
                    icon: Icons.casino_rounded,
                    style: GlossyButtonStyle.gold,
                    onPressed: () => _spinWheel(isFreeSpin: true),
                  )
                else
                  Glossy3DButton(
                    label: _isSpinning ? 'SPINNING...' : 'SPIN AGAIN',
                    icon: Icons.play_circle_fill_rounded,
                    style: GlossyButtonStyle.green,
                    showAdBadge: true,
                    onPressed: () {
                      if (_isSpinning) return;
                      AdService.instance.showRewardedAd(
                        onRewardEarned: () => _spinWheel(isFreeSpin: false),
                      );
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

class _WheelPainter extends CustomPainter {
  final List<_SpinSlice> slices;

  _WheelPainter({required this.slices});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final sweep = (2 * pi) / slices.length;

    for (int i = 0; i < slices.length; i++) {
      final startAngle = -pi / 2 + (i * sweep);
      final paint = Paint()
        ..color = slices[i].color
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        true,
        paint,
      );

      final borderPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        true,
        borderPaint,
      );

      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(startAngle + sweep / 2);

      final textPainter = TextPainter(
        text: TextSpan(
          text: slices[i].label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10.5,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: radius * 0.62);

      textPainter.paint(
        canvas,
        Offset(radius * 0.30, -textPainter.height / 2),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
