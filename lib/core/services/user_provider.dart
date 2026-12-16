import 'package:flutter/material.dart';
import 'storage_service.dart';

class UserProvider extends ChangeNotifier {
  int _coins = StorageService.coins;
  int _xp = StorageService.xp;
  int _streak = StorageService.streak;
  String _playerName = StorageService.playerName;
  int _avatarIndex = StorageService.avatarIndex;
  bool _isVipNoAds = StorageService.isVipNoAds;
  int _totalLevelsCompleted = StorageService.totalLevelsCompleted;

  bool _soundEnabled = StorageService.soundEnabled;
  bool _musicEnabled = StorageService.musicEnabled;
  bool _hapticEnabled = StorageService.hapticEnabled;
  bool _remindersEnabled = StorageService.remindersEnabled;

  int get coins => _coins;
  int get xp => _xp;
  int get playerLevel => (_xp ~/ 250) + 1;
  int get currentLevelXp => _xp % 250;
  int get streak => _streak;
  String get playerName => _playerName;
  int get avatarIndex => _avatarIndex;
  bool get isVipNoAds => _isVipNoAds;
  int get totalLevelsCompleted => _totalLevelsCompleted;

  bool get soundEnabled => _soundEnabled;
  bool get musicEnabled => _musicEnabled;
  bool get hapticEnabled => _hapticEnabled;
  bool get remindersEnabled => _remindersEnabled;

  int getModeLevel(String modeKey) => StorageService.getModeLevel(modeKey);

  void addCoins(int amount) {
    final multiplier = _isVipNoAds ? 2 : 1;
    _coins += amount * multiplier;
    StorageService.setCoins(_coins);
    notifyListeners();
  }

  bool spendCoins(int amount) {
    if (_coins < amount) return false;
    _coins -= amount;
    StorageService.setCoins(_coins);
    notifyListeners();
    return true;
  }

  void incrementStreak() {
    _streak += 1;
    StorageService.setStreak(_streak);
    notifyListeners();
  }

  void completeLevel({
    required String modeKey,
    int baseCoins = 25,
    int xpEarned = 50,
  }) {
    final nextLevel = getModeLevel(modeKey) + 1;
    StorageService.setModeLevel(modeKey, nextLevel);

    _totalLevelsCompleted += 1;
    StorageService.setTotalLevelsCompleted(_totalLevelsCompleted);

    _xp += xpEarned;
    StorageService.setXp(_xp);

    addCoins(baseCoins);
  }

  void updateProfile({required String name, required int avatar}) {
    if (name.trim().isNotEmpty) {
      _playerName = name.trim();
      StorageService.setPlayerName(_playerName);
    }
    _avatarIndex = avatar;
    StorageService.setAvatarIndex(_avatarIndex);
    notifyListeners();
  }

  void unlockVip() {
    _isVipNoAds = true;
    StorageService.setVipNoAds(true);
    notifyListeners();
  }

  void toggleSetting(String key, bool value) {
    switch (key) {
      case 'sound':
        _soundEnabled = value;
        StorageService.setSoundEnabled(value);
        break;
      case 'music':
        _musicEnabled = value;
        StorageService.setMusicEnabled(value);
        break;
      case 'haptic':
        _hapticEnabled = value;
        StorageService.setHapticEnabled(value);
        break;
      case 'reminders':
        _remindersEnabled = value;
        StorageService.setRemindersEnabled(value);
        break;
    }
    notifyListeners();
  }
}
