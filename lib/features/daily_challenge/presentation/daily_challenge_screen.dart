import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/services/user_provider.dart';
import '../../../core/widgets/victory_popup_modal.dart';
import '../../math_cross/presentation/math_cross_screen.dart';
import '../../sudoku/presentation/sudoku_screen.dart';
import '../../word_connect/presentation/word_connect_screen.dart';
import '../../word_guess/presentation/word_guess_screen.dart';

class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({super.key});

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  int _stage = 0;

  void _advanceStage() {
    if (_stage < 3) {
      setState(() => _stage++);
    } else {
      final user = context.read<UserProvider>();
      final dayLevel = user.getModeLevel('daily');
      user.completeLevel(modeKey: 'daily', baseCoins: 100, xpEarned: 150);
      user.incrementStreak();
      VictoryPopupModal.show(
        context,
        levelCompleted: dayLevel,
        coinsWon: 100,
        onNextLevel: () => Navigator.of(context).pop(),
        onHome: () => Navigator.of(context).pop(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (_stage) {
      case 0:
        return WordGuessScreen(
          key: const ValueKey('daily_0'),
          isDailyChallenge: true,
          onDailyStageComplete: _advanceStage,
        );
      case 1:
        return SudokuScreen(
          key: const ValueKey('daily_1'),
          isDailyChallenge: true,
          onDailyStageComplete: _advanceStage,
        );
      case 2:
        return WordConnectScreen(
          key: const ValueKey('daily_2'),
          isDailyChallenge: true,
          onDailyStageComplete: _advanceStage,
        );
      default:
        return MathCrossScreen(
          key: const ValueKey('daily_3'),
          isDailyChallenge: true,
          onDailyStageComplete: _advanceStage,
        );
    }
  }
}
