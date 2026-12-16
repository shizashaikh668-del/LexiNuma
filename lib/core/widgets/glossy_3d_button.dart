import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../services/feedback_service.dart';

enum GlossyButtonStyle { green, gold, cyan, slate }

class Glossy3DButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final GlossyButtonStyle style;
  final IconData? icon;
  final bool showAdBadge;
  final double height;
  final double? width;
  final double fontSize;

  const Glossy3DButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = GlossyButtonStyle.green,
    this.icon,
    this.showAdBadge = false,
    this.height = 52,
    this.width,
    this.fontSize = 18,
  });

  @override
  State<Glossy3DButton> createState() => _Glossy3DButtonState();
}

class _Glossy3DButtonState extends State<Glossy3DButton> {
  bool _isPressed = false;

  LinearGradient get _gradient {
    switch (widget.style) {
      case GlossyButtonStyle.green:
        return AppColors.greenButtonGradient;
      case GlossyButtonStyle.gold:
        return AppColors.goldGradient;
      case GlossyButtonStyle.cyan:
        return AppColors.cyanButtonGradient;
      case GlossyButtonStyle.slate:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4A3D82), Color(0xFF352A63)],
        );
    }
  }

  Color get _lipColor {
    switch (widget.style) {
      case GlossyButtonStyle.green:
        return AppColors.greenShadow;
      case GlossyButtonStyle.gold:
        return AppColors.goldShadow;
      case GlossyButtonStyle.cyan:
        return AppColors.cyanShadow;
      case GlossyButtonStyle.slate:
        return const Color(0xFF211942);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double pressOffset = _isPressed ? 4.0 : 0.0;

    return GestureDetector(
      onTapDown: (_) {
        FeedbackService.tap();
        setState(() => _isPressed = true);
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: SizedBox(
        width: widget.width ?? double.infinity,
        height: widget.height + 5,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 5,
              height: widget.height,
              child: Container(
                decoration: BoxDecoration(
                  color: _lipColor,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 70),
              left: 0,
              right: 0,
              top: pressOffset,
              height: widget.height,
              child: Container(
                decoration: BoxDecoration(
                  gradient: _gradient,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: 3,
                      left: 10,
                      right: 10,
                      height: widget.height * 0.35,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.icon != null) ...[
                            Icon(widget.icon, color: Colors.white, size: 22),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            widget.label,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: widget.fontSize,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                              shadows: const [
                                Shadow(
                                  color: Colors.black38,
                                  offset: Offset(0, 2),
                                  blurRadius: 3,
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
            ),
            if (widget.showAdBadge)
              Positioned(
                top: pressOffset - 6,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1644),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.goldLight, width: 1.2),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.play_circle_fill, color: AppColors.goldLight, size: 12),
                      SizedBox(width: 3),
                      Text(
                        'AD',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
