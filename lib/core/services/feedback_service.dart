import 'package:flutter/services.dart';
import 'storage_service.dart';

class FeedbackService {
  FeedbackService._();

  static void tap() {
    if (StorageService.hapticEnabled) {
      HapticFeedback.lightImpact();
    }
    if (StorageService.soundEnabled) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  static void wheelTick() {
    if (StorageService.hapticEnabled) {
      HapticFeedback.selectionClick();
    }
  }

  static void success() {
    if (StorageService.hapticEnabled) {
      HapticFeedback.mediumImpact();
    }
    if (StorageService.soundEnabled) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  static void error() {
    if (StorageService.hapticEnabled) {
      HapticFeedback.heavyImpact();
    }
  }
}
