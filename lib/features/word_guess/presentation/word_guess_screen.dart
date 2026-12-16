import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/user_provider.dart';
import '../../../core/widgets/top_status_bar.dart';
import '../../../core/widgets/victory_popup_modal.dart';
import '../../profile_settings/presentation/profile_and_settings_modals.dart';
import '../../shop/presentation/get_coins_modal.dart';

class WordGuessScreen extends StatefulWidget {
  final bool isDailyChallenge;
  final VoidCallback? onDailyStageComplete;

  const WordGuessScreen({
    super.key,
    this.isDailyChallenge = false,
    this.onDailyStageComplete,
  });

  @override
  State<WordGuessScreen> createState() => _WordGuessScreenState();
}

enum _LetterState { empty, absent, present, correct }

class _WordGuessScreenState extends State<WordGuessScreen> {
  static const int _maxRows = 4;
  static const int _wordLength = 5;

  static const List<String> _wordBank = [
    'BRAIN', 'LOGIC', 'SPARK', 'SMART', 'QUEST',
    'SHINE', 'FOCUS', 'PRIZE', 'SWIFT', 'CROWN',
    'GLOBE', 'PIXEL', 'CHESS', 'SOLVE', 'MAGIC',
    'THINK', 'POWER', 'LIGHT', 'CRAFT', 'DREAM',
  ];

  static const List<List<String>> _keyboardRows = [
    ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'],
    ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L'],
    ['ENTER', 'Z', 'X', 'C', 'V', 'B', 'N', 'M', 'DEL'],
  ];

  late String _targetWord;
  late List<List<String>> _board;
  late List<List<_LetterState>> _states;
  final Map<String, _LetterState> _keyStates = {};
  int _currentRow = 0;
  int _currentCol = 0;
  bool _roundOver = false;

  @override
  void initState() {
    super.initState();
    _initLevel();
  }

  void _initLevel() {
    final user = context.read<UserProvider>();
    final level = user.getModeLevel('word_guess');
    _targetWord = _wordBank[(level - 1) % _wordBank.length];
    _board = List.generate(_maxRows, (_) => List.filled(_wordLength, ''));
    _states = List.generate(_maxRows, (_) => List.filled(_wordLength, _LetterState.empty));
    _keyStates.clear();
    _currentRow = 0;
    _currentCol = 0;
    _roundOver = false;
  }

  void _onKeyTap(String key) {
    if (_roundOver) return;

    if (key == 'DEL') {
      if (_currentCol > 0) {
        setState(() {
          _currentCol--;
          _board[_currentRow][_currentCol] = '';
        });
      }
      return;
    }

    if (key == 'ENTER') {
      _submitRow();
      return;
    }

    if (_currentCol < _wordLength) {
      setState(() {
        _board[_currentRow][_currentCol] = key;
        _currentCol++;
      });
    }
  }

  void _submitRow() {
    if (_currentCol < _wordLength) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter all 5 letters first!'),
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }

    final guess = _board[_currentRow].join();
    final targetChars = _targetWord.split('');
    final rowStates = List<_LetterState>.filled(_wordLength, _LetterState.absent);
    final used = List<bool>.filled(_wordLength, false);

    for (int i = 0; i < _wordLength; i++) {
      if (guess[i] == targetChars[i]) {
        rowStates[i] = _LetterState.correct;
        used[i] = true;
      }
    }

    for (int i = 0; i < _wordLength; i++) {
      if (rowStates[i] == _LetterState.correct) continue;
      for (int j = 0; j < _wordLength; j++) {
        if (!used[j] && guess[i] == targetChars[j]) {
          rowStates[i] = _LetterState.present;
          used[j] = true;
          break;
        }
      }
    }

    setState(() {
      _states[_currentRow] = rowStates;
      for (int i = 0; i < _wordLength; i++) {
        final ch = guess[i];
        final prev = _keyStates[ch];
        final next = rowStates[i];
        if (prev != _LetterState.correct) {
          if (next == _LetterState.correct ||
              (next == _LetterState.present && prev != _LetterState.present) ||
              prev == null) {
            _keyStates[ch] = next;
          }
        }
      }
    });

    if (guess == _targetWord) {
      _roundOver = true;
      final user = context.read<UserProvider>();
      final completedLevel = user.getModeLevel('word_guess');
      if (widget.isDailyChallenge && widget.onDailyStageComplete != null) {
        widget.onDailyStageComplete!();
        return;
      }
      user.completeLevel(modeKey: 'word_guess', baseCoins: 30, xpEarned: 60);
      VictoryPopupModal.show(
        context,
        levelCompleted: completedLevel,
        coinsWon: 30,
        onNextLevel: () {
          setState(() => _initLevel());
        },
        onHome: () => Navigator.of(context).pop(),
      );
      return;
    }

    if (_currentRow == _maxRows - 1) {
      _roundOver = true;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          backgroundColor: AppColors.cardSurface,
          title: const Text('Out of Tries!', style: TextStyle(color: AppColors.goldLight)),
          content: Text(
            'The word was $_targetWord. Try again!',
            style: const TextStyle(color: Colors.white),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() => _initLevel());
              },
              child: const Text('RETRY', style: TextStyle(color: AppColors.greenLight)),
            ),
          ],
        ),
      );
    } else {
      setState(() {
        _currentRow++;
        _currentCol = 0;
      });
    }
  }

  void _useHint() {
    if (_roundOver) return;
    final user = context.read<UserProvider>();
    if (!user.spendCoins(50)) {
      GetCoinsModal.show(context);
      return;
    }

    for (int i = 0; i < _wordLength; i++) {
      final ch = _targetWord[i];
      if (_keyStates[ch] != _LetterState.correct) {
        setState(() {
          _board[_currentRow][i] = ch;
          _keyStates[ch] = _LetterState.correct;
          if (_currentCol <= i) _currentCol = i + 1;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hint: Letter #${i + 1} is "$ch"'),
            backgroundColor: AppColors.greenPrimary,
            duration: const Duration(seconds: 2),
          ),
        );
        return;
      }
    }
  }

  Color _tileColor(_LetterState state) {
    switch (state) {
      case _LetterState.correct:
        return AppColors.greenPrimary;
      case _LetterState.present:
        return AppColors.orangePrimary;
      case _LetterState.absent:
        return const Color(0xFF231A47);
      case _LetterState.empty:
        return AppColors.cardDarkSlot;
    }
  }

  Widget _buildKeyTile(String key) {
    final isEnter = key == 'ENTER';
    final isDel = key == 'DEL';
    final isSpecial = isEnter || isDel;
    final state = _keyStates[key] ?? _LetterState.empty;

    Color topColor = const Color(0xFF4A3791);
    Color bottomColor = const Color(0xFF302266);
    Color shadowColor = const Color(0xFF160E36);

    if (isEnter) {
      topColor = AppColors.greenLight;
      bottomColor = AppColors.greenPrimary;
      shadowColor = const Color(0xFF14532D);
    } else if (isDel) {
      topColor = const Color(0xFF5D42A6);
      bottomColor = const Color(0xFF3D2975);
      shadowColor = const Color(0xFF1C1240);
    } else if (state == _LetterState.correct) {
      topColor = AppColors.greenLight;
      bottomColor = AppColors.greenPrimary;
      shadowColor = const Color(0xFF14532D);
    } else if (state == _LetterState.present) {
      topColor = AppColors.orangeLight;
      bottomColor = AppColors.orangePrimary;
      shadowColor = const Color(0xFF7C2D12);
    } else if (state == _LetterState.absent) {
      topColor = const Color(0xFF241B46);
      bottomColor = const Color(0xFF1B1436);
      shadowColor = const Color(0xFF100B24);
    }

    return Expanded(
      flex: isSpecial ? 16 : 10,
      child: GestureDetector(
        onTap: () => _onKeyTap(key),
        child: Container(
          height: 62,
          margin: const EdgeInsets.symmetric(horizontal: 2.5),
          decoration: BoxDecoration(
            color: shadowColor,
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.only(bottom: 4.5),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [topColor, bottomColor],
              ),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: Colors.white.withValues(alpha: state == _LetterState.absent ? 0.08 : 0.28),
                width: 1,
              ),
            ),
            child: Center(
              child: isDel
                  ? const Icon(Icons.backspace_rounded, color: Colors.white, size: 22)
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Text(
                          key,
                          style: TextStyle(
                            color: state == _LetterState.absent ? Colors.white54 : Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: isEnter ? 13 : 18,
                            letterSpacing: isEnter ? 0.5 : 0,
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final level = context.watch<UserProvider>().getModeLevel('word_guess');

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.mainBackgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              TopStatusBar(
                centerTitle: widget.isDailyChallenge ? 'DAILY 1/4' : 'WORD LV.$level',
                onBack: () => Navigator.of(context).pop(),
                onCoinsTap: () => GetCoinsModal.show(context),
                onSettingsTap: () => ProfileAndSettingsModals.showSettings(context),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Guess the 5-letter word',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                    GestureDetector(
                      onTap: _useHint,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.cardSurface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.goldLight),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.lightbulb_rounded, color: AppColors.goldLight, size: 16),
                            SizedBox(width: 4),
                            Text(
                              'Hint (50)',
                              style: TextStyle(
                                color: AppColors.goldLight,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // 4x5 Word Grid positioned right below the hint bar (Yellow zone)
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 350),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    children: List.generate(_maxRows, (r) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(_wordLength, (c) {
                            final letter = _board[r][c];
                            final state = _states[r][c];
                            final isActive = r == _currentRow && c == _currentCol;
                            return Expanded(
                              child: AspectRatio(
                                aspectRatio: 1,
                                child: Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 4),
                                  decoration: BoxDecoration(
                                    color: _tileColor(state),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isActive
                                          ? AppColors.goldLight
                                          : (letter.isNotEmpty
                                              ? AppColors.cyanLight
                                              : AppColors.cardBorderSubtle),
                                      width: isActive ? 2.4 : 1.6,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      letter,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 26,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      );
                    }),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              // Expanded 3D Staggered QWERTY Keyboard filling up to the Red zone
              Expanded(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(6, 0, 6, 12),
                  padding: const EdgeInsets.fromLTRB(6, 14, 6, 12),
                  decoration: BoxDecoration(
                    color: AppColors.cardDarkSlot.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.cardBorderSubtle, width: 1.3),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(_keyboardRows.length, (rowIndex) {
                      final row = _keyboardRows[rowIndex];
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (rowIndex == 1) const Spacer(flex: 5),
                          ...row.map(_buildKeyTile),
                          if (rowIndex == 1) const Spacer(flex: 5),
                        ],
                      );
                    }),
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
