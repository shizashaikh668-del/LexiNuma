import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/user_provider.dart';
import '../../../core/widgets/glossy_3d_button.dart';
import '../../../core/widgets/top_status_bar.dart';
import '../../../core/widgets/victory_popup_modal.dart';
import '../../profile_settings/presentation/profile_and_settings_modals.dart';
import '../../shop/presentation/get_coins_modal.dart';

class MathCrossScreen extends StatefulWidget {
  final bool isDailyChallenge;
  final VoidCallback? onDailyStageComplete;

  const MathCrossScreen({
    super.key,
    this.isDailyChallenge = false,
    this.onDailyStageComplete,
  });

  @override
  State<MathCrossScreen> createState() => _MathCrossScreenState();
}

class _MathCrossScreenState extends State<MathCrossScreen> {
  late List<int> _solution;
  late List<int?> _board;
  late List<bool> _isFixed;
  late List<int> _bankTiles;
  int _selectedSlot = 0;

  @override
  void initState() {
    super.initState();
    _initLevel();
  }

  void _initLevel() {
    final level = context.read<UserProvider>().getModeLevel('math_cross');
    final a = 2 + (level % 5);
    final b = 3 + ((level * 2) % 6);
    final c = a + b;

    final d = 4 + ((level * 3) % 5);
    final e = 1 + (level % 4);
    final f = d + e;

    final g = a + d;
    final h = b + e;
    final i = c + f;

    _solution = [a, b, c, d, e, f, g, h, i];
    const blankIndices = [1, 3, 5, 7];

    _board = List<int?>.from(_solution);
    _isFixed = List<bool>.filled(9, true);
    _bankTiles = [];

    for (final idx in blankIndices) {
      _board[idx] = null;
      _isFixed[idx] = false;
      _bankTiles.add(_solution[idx]);
    }
    _bankTiles.shuffle();
    _selectedSlot = blankIndices.first;
  }

  void _placeNumber(int value) {
    if (_isFixed[_selectedSlot]) return;
    setState(() {
      _board[_selectedSlot] = value;
      for (int i = 0; i < 9; i++) {
        if (!_isFixed[i] && _board[i] == null) {
          _selectedSlot = i;
          break;
        }
      }
    });
  }

  void _checkSolution() {
    for (int i = 0; i < 9; i++) {
      if (_board[i] != _solution[i]) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Some equations do not balance yet—check highlighted slots!'),
            backgroundColor: Colors.redAccent,
            duration: Duration(seconds: 2),
          ),
        );
        return;
      }
    }

    final user = context.read<UserProvider>();
    final completedLevel = user.getModeLevel('math_cross');
    if (widget.isDailyChallenge && widget.onDailyStageComplete != null) {
      widget.onDailyStageComplete!();
      return;
    }
    user.completeLevel(modeKey: 'math_cross', baseCoins: 30, xpEarned: 60);
    VictoryPopupModal.show(
      context,
      levelCompleted: completedLevel,
      coinsWon: 30,
      onNextLevel: () => setState(() => _initLevel()),
      onHome: () => Navigator.of(context).pop(),
    );
  }

  void _useHint() {
    final user = context.read<UserProvider>();
    if (!user.spendCoins(50)) {
      GetCoinsModal.show(context);
      return;
    }

    for (int i = 0; i < 9; i++) {
      if (!_isFixed[i] && _board[i] != _solution[i]) {
        setState(() {
          _selectedSlot = i;
          _board[i] = _solution[i];
        });
        return;
      }
    }
  }

  Widget _buildCell(int solIndex) {
    final fixed = _isFixed[solIndex];
    final val = _board[solIndex];
    final isSelected = _selectedSlot == solIndex;

    return GestureDetector(
      onTap: fixed ? null : () => setState(() => _selectedSlot = solIndex),
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: fixed
              ? AppColors.cardDarkSlot
              : (isSelected
                  ? const Color(0xFFE879F9).withValues(alpha: 0.4)
                  : AppColors.cardSurface),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: fixed
                ? AppColors.cardBorderSubtle
                : (isSelected ? AppColors.goldLight : const Color(0xFFE879F9)),
            width: isSelected ? 2.4 : 1.6,
          ),
        ),
        child: Center(
          child: Text(
            val == null ? '?' : '$val',
            style: TextStyle(
              color: fixed
                  ? Colors.white
                  : (val == null ? Colors.white38 : AppColors.goldLight),
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOperator(String op) {
    return SizedBox(
      width: 28,
      height: 28,
      child: Center(
        child: Text(
          op,
          style: const TextStyle(
            color: AppColors.cyanLight,
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final level = context.watch<UserProvider>().getModeLevel('math_cross');

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.mainBackgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              TopStatusBar(
                centerTitle: widget.isDailyChallenge ? 'DAILY 4/4' : 'MATH LV.$level',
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
                    const Text(
                      'Solve rows & columns',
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
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardDarkSlot.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE879F9), width: 1.8),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildCell(0),
                        _buildOperator('+'),
                        _buildCell(1),
                        _buildOperator('='),
                        _buildCell(2),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(width: 52, child: _buildOperator('+')),
                        const SizedBox(width: 28),
                        SizedBox(width: 52, child: _buildOperator('+')),
                        const SizedBox(width: 28),
                        SizedBox(width: 52, child: _buildOperator('+')),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildCell(3),
                        _buildOperator('+'),
                        _buildCell(4),
                        _buildOperator('='),
                        _buildCell(5),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(width: 52, child: _buildOperator('=')),
                        const SizedBox(width: 28),
                        SizedBox(width: 52, child: _buildOperator('=')),
                        const SizedBox(width: 28),
                        SizedBox(width: 52, child: _buildOperator('=')),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildCell(6),
                        _buildOperator('+'),
                        _buildCell(7),
                        _buildOperator('='),
                        _buildCell(8),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),
              const Text(
                'TAP A NUMBER TO PLACE IN SELECTED SLOT',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: _bankTiles.map((tileValue) {
                  return GestureDetector(
                    onTap: () => _placeNumber(tileValue),
                    child: Container(
                      width: 60,
                      height: 56,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        gradient: AppColors.goldGradient,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Center(
                        child: Text(
                          '$tileValue',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                child: Glossy3DButton(
                  label: 'CHECK EQUATIONS',
                  style: GlossyButtonStyle.green,
                  onPressed: _checkSolution,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
