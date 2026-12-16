import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/user_provider.dart';
import '../../../core/widgets/glossy_3d_button.dart';
import '../../../core/widgets/top_status_bar.dart';
import '../../../core/widgets/victory_popup_modal.dart';
import '../../profile_settings/presentation/profile_and_settings_modals.dart';
import '../../shop/presentation/get_coins_modal.dart';

class WordConnectScreen extends StatefulWidget {
  final bool isDailyChallenge;
  final VoidCallback? onDailyStageComplete;

  const WordConnectScreen({
    super.key,
    this.isDailyChallenge = false,
    this.onDailyStageComplete,
  });

  @override
  State<WordConnectScreen> createState() => _WordConnectScreenState();
}

class _WordConnectPuzzle {
  final List<String> letters;
  final List<String> targetWords;

  const _WordConnectPuzzle({
    required this.letters,
    required this.targetWords,
  });
}

class _WordConnectScreenState extends State<WordConnectScreen> {
  static const List<_WordConnectPuzzle> _puzzles = [
    _WordConnectPuzzle(
      letters: ['S', 'T', 'A', 'R'],
      targetWords: ['STAR', 'ARTS', 'RATS', 'ART', 'RAT'],
    ),
    _WordConnectPuzzle(
      letters: ['P', 'L', 'A', 'Y'],
      targetWords: ['PLAY', 'PAL', 'LAP', 'PAY', 'LAY'],
    ),
    _WordConnectPuzzle(
      letters: ['M', 'I', 'N', 'D'],
      targetWords: ['MIND', 'DIM', 'DIN', 'MID'],
    ),
    _WordConnectPuzzle(
      letters: ['C', 'O', 'I', 'N', 'S'],
      targetWords: ['COINS', 'COIN', 'ICON', 'SON', 'SIN'],
    ),
    _WordConnectPuzzle(
      letters: ['S', 'M', 'A', 'R', 'T'],
      targetWords: ['SMART', 'ARTS', 'STAR', 'MARS', 'ART'],
    ),
  ];

  late _WordConnectPuzzle _puzzle;
  late List<String> _wheelLetters;
  final Set<String> _foundWords = {};
  final List<int> _selectedIndices = [];

  @override
  void initState() {
    super.initState();
    _initLevel();
  }

  void _initLevel() {
    final level = context.read<UserProvider>().getModeLevel('word_connect');
    _puzzle = _puzzles[(level - 1) % _puzzles.length];
    _wheelLetters = List<String>.from(_puzzle.letters);
    _foundWords.clear();
    _selectedIndices.clear();
  }

  String get _currentWord =>
      _selectedIndices.map((idx) => _wheelLetters[idx]).join();

  void _toggleLetter(int index) {
    setState(() {
      if (_selectedIndices.contains(index)) {
        if (_selectedIndices.last == index) {
          _selectedIndices.removeLast();
        }
      } else {
        _selectedIndices.add(index);
      }
    });
  }

  void _submitWord() {
    final word = _currentWord;
    if (word.isEmpty) return;

    if (_foundWords.contains(word)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Already found!'),
          duration: Duration(milliseconds: 900),
        ),
      );
      setState(() => _selectedIndices.clear());
      return;
    }

    if (_puzzle.targetWords.contains(word)) {
      setState(() {
        _foundWords.add(word);
        _selectedIndices.clear();
      });

      if (_foundWords.length == _puzzle.targetWords.length) {
        final user = context.read<UserProvider>();
        final completedLevel = user.getModeLevel('word_connect');
        if (widget.isDailyChallenge && widget.onDailyStageComplete != null) {
          widget.onDailyStageComplete!();
          return;
        }
        user.completeLevel(modeKey: 'word_connect', baseCoins: 30, xpEarned: 60);
        VictoryPopupModal.show(
          context,
          levelCompleted: completedLevel,
          coinsWon: 30,
          onNextLevel: () => setState(() => _initLevel()),
          onHome: () => Navigator.of(context).pop(),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Not in target list—try another combo!'),
          duration: Duration(milliseconds: 900),
        ),
      );
      setState(() => _selectedIndices.clear());
    }
  }

  void _useHint() {
    final user = context.read<UserProvider>();
    if (!user.spendCoins(50)) {
      GetCoinsModal.show(context);
      return;
    }

    for (final w in _puzzle.targetWords) {
      if (!_foundWords.contains(w)) {
        setState(() {
          _foundWords.add(w);
          _selectedIndices.clear();
        });
        if (_foundWords.length == _puzzle.targetWords.length) {
          final completedLevel = user.getModeLevel('word_connect');
          if (widget.isDailyChallenge && widget.onDailyStageComplete != null) {
            widget.onDailyStageComplete!();
            return;
          }
          user.completeLevel(modeKey: 'word_connect', baseCoins: 30, xpEarned: 60);
          VictoryPopupModal.show(
            context,
            levelCompleted: completedLevel,
            coinsWon: 30,
            onNextLevel: () => setState(() => _initLevel()),
            onHome: () => Navigator.of(context).pop(),
          );
        }
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final level = context.watch<UserProvider>().getModeLevel('word_connect');

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.mainBackgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              TopStatusBar(
                centerTitle: widget.isDailyChallenge ? 'DAILY 3/4' : 'CONNECT LV.$level',
                onBack: () => Navigator.of(context).pop(),
                onCoinsTap: () => GetCoinsModal.show(context),
                onSettingsTap: () => ProfileAndSettingsModals.showSettings(context),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Words: ${_foundWords.length} / ${_puzzle.targetWords.length}',
                      style: const TextStyle(
                        color: AppColors.greenLight,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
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
                              'Reveal Word (50)',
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
              // Target Word Slots
              Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: _puzzle.targetWords.map((word) {
                  final isFound = _foundWords.contains(word);
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: isFound
                          ? AppColors.greenPrimary.withValues(alpha: 0.25)
                          : AppColors.cardDarkSlot,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isFound ? AppColors.greenLight : AppColors.cardBorderSubtle,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(word.length, (i) {
                        return Container(
                          width: 24,
                          height: 28,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: isFound ? AppColors.greenPrimary : AppColors.cardSurface,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Center(
                            child: Text(
                              isFound ? word[i] : '',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  );
                }).toList(),
              ),
              const Spacer(),
              // Active Word Preview Pill
              Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 22),
                decoration: BoxDecoration(
                  color: AppColors.cardDarkSlot,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.goldLight, width: 1.5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _currentWord.isEmpty ? 'TAP LETTERS' : _currentWord,
                      style: TextStyle(
                        color: _currentWord.isEmpty ? Colors.white38 : AppColors.goldLight,
                        fontWeight: FontWeight.w900,
                        fontSize: 20,
                        letterSpacing: 2.0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Circular Letter Wheel
              SizedBox(
                width: 230,
                height: 230,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 210,
                      height: 210,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.cardDarkSlot.withValues(alpha: 0.85),
                        border: Border.all(color: AppColors.greenLight, width: 2),
                      ),
                    ),
                    // Shuffle button in center
                    GestureDetector(
                      onTap: () => setState(() {
                        _selectedIndices.clear();
                        _wheelLetters.shuffle();
                      }),
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.cardSurface,
                          border: Border.all(color: AppColors.cardBorderSubtle),
                        ),
                        child: const Icon(Icons.shuffle_rounded,
                            color: AppColors.textSecondary, size: 24),
                      ),
                    ),
                    ...List.generate(_wheelLetters.length, (i) {
                      final angle = (2 * pi * i / _wheelLetters.length) - (pi / 2);
                      const radius = 74.0;
                      final dx = cos(angle) * radius;
                      final dy = sin(angle) * radius;
                      final isSelected = _selectedIndices.contains(i);

                      return Transform.translate(
                        offset: Offset(dx, dy),
                        child: GestureDetector(
                          onTap: () => _toggleLetter(i),
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: isSelected
                                  ? AppColors.goldGradient
                                  : AppColors.greenButtonGradient,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: Center(
                              child: Text(
                                _wheelLetters[i],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 22,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Submit & Clear Controls
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Glossy3DButton(
                        label: 'CLEAR',
                        style: GlossyButtonStyle.slate,
                        height: 46,
                        fontSize: 15,
                        onPressed: () => setState(() => _selectedIndices.clear()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: Glossy3DButton(
                        label: 'SUBMIT WORD',
                        style: GlossyButtonStyle.green,
                        height: 46,
                        fontSize: 15,
                        onPressed: _submitWord,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
