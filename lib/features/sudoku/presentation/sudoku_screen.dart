import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/user_provider.dart';
import '../../../core/widgets/top_status_bar.dart';
import '../../../core/widgets/victory_popup_modal.dart';
import '../../profile_settings/presentation/profile_and_settings_modals.dart';
import '../../shop/presentation/get_coins_modal.dart';

class SudokuScreen extends StatefulWidget {
  final bool isDailyChallenge;
  final VoidCallback? onDailyStageComplete;

  const SudokuScreen({
    super.key,
    this.isDailyChallenge = false,
    this.onDailyStageComplete,
  });

  @override
  State<SudokuScreen> createState() => _SudokuScreenState();
}

class _SudokuScreenState extends State<SudokuScreen> {
  // Base valid 6x6 solution shifted per level for instant variety
  static const List<List<int>> _baseSolution = [
    [1, 2, 3, 4, 5, 6],
    [4, 5, 6, 1, 2, 3],
    [2, 3, 1, 6, 4, 5],
    [5, 6, 4, 3, 1, 2],
    [3, 1, 2, 5, 6, 4],
    [6, 4, 5, 2, 3, 1],
  ];

  late List<List<int>> _solution;
  late List<List<int>> _grid;
  late List<List<bool>> _isFixed;
  int _selectedRow = 0;
  int _selectedCol = 0;
  int _mistakes = 0;

  @override
  void initState() {
    super.initState();
    _initBoard();
  }

  void _initBoard() {
    final level = context.read<UserProvider>().getModeLevel('sudoku');
    final shift = (level - 1) % 6;

    _solution = List.generate(6, (r) {
      return List.generate(6, (c) {
        final raw = _baseSolution[r][c];
        return ((raw + shift - 1) % 6) + 1;
      });
    });

    final blanksToCreate = (10 + (level * 2)).clamp(10, 22);
    _grid = List.generate(6, (r) => List<int>.from(_solution[r]));
    _isFixed = List.generate(6, (_) => List<bool>.filled(6, true));

    int removed = 0;
    int seed = level * 7;
    while (removed < blanksToCreate) {
      seed = (seed * 31 + 17) % 36;
      final r = seed ~/ 6;
      final c = seed % 6;
      if (_grid[r][c] != 0) {
        _grid[r][c] = 0;
        _isFixed[r][c] = false;
        removed++;
      }
    }

    _mistakes = 0;
    // Select first editable cell
    for (int r = 0; r < 6; r++) {
      for (int c = 0; c < 6; c++) {
        if (!_isFixed[r][c]) {
          _selectedRow = r;
          _selectedCol = c;
          return;
        }
      }
    }
  }

  void _enterNumber(int num) {
    if (_isFixed[_selectedRow][_selectedCol]) return;

    if (_solution[_selectedRow][_selectedCol] == num) {
      setState(() {
        _grid[_selectedRow][_selectedCol] = num;
      });
      _checkWin();
    } else {
      setState(() {
        _mistakes++;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Wrong number! Mistakes: $_mistakes / 3'),
          backgroundColor: Colors.redAccent,
          duration: const Duration(seconds: 1),
        ),
      );
      if (_mistakes >= 3) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            backgroundColor: AppColors.cardSurface,
            title: const Text('3 Mistakes!', style: TextStyle(color: AppColors.goldLight)),
            content: const Text(
              'You reached 3 mistakes. Restart this board?',
              style: TextStyle(color: Colors.white),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  setState(() => _initBoard());
                },
                child: const Text('RETRY', style: TextStyle(color: AppColors.greenLight)),
              ),
            ],
          ),
        );
      }
    }
  }

  void _useHint() {
    final user = context.read<UserProvider>();
    if (!user.spendCoins(50)) {
      GetCoinsModal.show(context);
      return;
    }

    for (int r = 0; r < 6; r++) {
      for (int c = 0; c < 6; c++) {
        if (_grid[r][c] == 0) {
          setState(() {
            _selectedRow = r;
            _selectedCol = c;
            _grid[r][c] = _solution[r][c];
          });
          _checkWin();
          return;
        }
      }
    }
  }

  void _checkWin() {
    for (int r = 0; r < 6; r++) {
      for (int c = 0; c < 6; c++) {
        if (_grid[r][c] != _solution[r][c]) return;
      }
    }

    final user = context.read<UserProvider>();
    final completedLevel = user.getModeLevel('sudoku');
    if (widget.isDailyChallenge && widget.onDailyStageComplete != null) {
      widget.onDailyStageComplete!();
      return;
    }
    user.completeLevel(modeKey: 'sudoku', baseCoins: 30, xpEarned: 60);
    VictoryPopupModal.show(
      context,
      levelCompleted: completedLevel,
      coinsWon: 30,
      onNextLevel: () => setState(() => _initBoard()),
      onHome: () => Navigator.of(context).pop(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final level = context.watch<UserProvider>().getModeLevel('sudoku');

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.mainBackgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              TopStatusBar(
                centerTitle: widget.isDailyChallenge ? 'DAILY 2/4' : 'SUDOKU LV.$level',
                onBack: () => Navigator.of(context).pop(),
                onCoinsTap: () => GetCoinsModal.show(context),
                onSettingsTap: () => ProfileAndSettingsModals.showSettings(context),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Mistakes: $_mistakes / 3',
                      style: const TextStyle(
                        color: AppColors.orangeLight,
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
              const Spacer(),
              // 6x6 Sudoku Board (2x3 Sub-boxes)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.cardDarkSlot,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.cyanLight, width: 2),
                ),
                child: Column(
                  children: List.generate(6, (r) {
                    return Row(
                      children: List.generate(6, (c) {
                        final val = _grid[r][c];
                        final isSelected = r == _selectedRow && c == _selectedCol;
                        final isHighlighted = r == _selectedRow || c == _selectedCol;
                        final fixed = _isFixed[r][c];

                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() {
                              _selectedRow = r;
                              _selectedCol = c;
                            }),
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: Container(
                                margin: EdgeInsets.only(
                                  right: c == 2 ? 4 : 1.5,
                                  left: c == 3 ? 4 : 1.5,
                                  bottom: (r == 1 || r == 3) ? 4 : 1.5,
                                  top: (r == 2 || r == 4) ? 4 : 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.cyanPrimary.withValues(alpha: 0.45)
                                      : (isHighlighted
                                          ? AppColors.cardSurface
                                          : const Color(0xFF1F1642)),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.goldLight
                                        : AppColors.cardBorderSubtle,
                                    width: isSelected ? 2 : 1,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    val == 0 ? '' : '$val',
                                    style: TextStyle(
                                      color: fixed ? Colors.white : AppColors.cyanLight,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    );
                  }),
                ),
              ),
              const Spacer(),
              // 1-6 Number Pad
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Row(
                  children: List.generate(6, (idx) {
                    final num = idx + 1;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => _enterNumber(num),
                        child: Container(
                          height: 54,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            gradient: AppColors.cyanButtonGradient,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '$num',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
