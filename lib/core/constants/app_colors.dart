import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color bgTop = Color(0xFF1A1438);
  static const Color bgMiddle = Color(0xFF281D56);
  static const Color bgBottom = Color(0xFF181232);

  static const LinearGradient mainBackgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgTop, bgMiddle, bgBottom],
  );

  static const Color cardSurface = Color(0xFF2E2262);
  static const Color cardDarkSlot = Color(0xFF1E1644);
  static const Color cardBorderSubtle = Color(0xFF4A3B8C);

  static const Color goldLight = Color(0xFFFFE066);
  static const Color goldPrimary = Color(0xFFFFB703);
  static const Color goldShadow = Color(0xFFB86B00);

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFD147), Color(0xFFF59E0B)],
  );

  static const Color greenLight = Color(0xFF4ADE80);
  static const Color greenPrimary = Color(0xFF22C55E);
  static const Color greenShadow = Color(0xFF15803D);

  static const LinearGradient greenButtonGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [greenLight, greenPrimary],
  );

  static const Color cyanLight = Color(0xFF38BDF8);
  static const Color cyanPrimary = Color(0xFF0284C7);
  static const Color cyanShadow = Color(0xFF0369A1);

  static const LinearGradient cyanButtonGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [cyanLight, cyanPrimary],
  );

  static const Color orangeLight = Color(0xFFFB923C);
  static const Color orangePrimary = Color(0xFFEA580C);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFC4B5FD);
  static const Color textMuted = Color(0xFF8B7EC8);
}
