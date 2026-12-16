import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static int get coins => _prefs.getInt('coins') ?? 250;
  static Future<void> setCoins(int value) => _prefs.setInt('coins', value);

  static int get xp => _prefs.getInt('xp') ?? 150;
  static Future<void> setXp(int value) => _prefs.setInt('xp', value);

  static int get streak => _prefs.getInt('streak') ?? 1;
  static Future<void> setStreak(int value) => _prefs.setInt('streak', value);

  static String get playerName => _prefs.getString('playerName') ?? 'BrainMaster_01';
  static Future<void> setPlayerName(String value) => _prefs.setString('playerName', value);

  static int get avatarIndex => _prefs.getInt('avatarIndex') ?? 0;
  static Future<void> setAvatarIndex(int value) => _prefs.setInt('avatarIndex', value);

  static bool get isVipNoAds => _prefs.getBool('isVipNoAds') ?? false;
  static Future<void> setVipNoAds(bool value) => _prefs.setBool('isVipNoAds', value);

  static int get totalLevelsCompleted => _prefs.getInt('totalLevelsCompleted') ?? 0;
  static Future<void> setTotalLevelsCompleted(int value) =>
      _prefs.setInt('totalLevelsCompleted', value);

  static int getModeLevel(String modeKey) => _prefs.getInt('level_$modeKey') ?? 1;
  static Future<void> setModeLevel(String modeKey, int level) =>
      _prefs.setInt('level_$modeKey', level);

  static String get lastSpinDate => _prefs.getString('lastSpinDate') ?? '';
  static Future<void> setLastSpinDate(String date) =>
      _prefs.setString('lastSpinDate', date);

  static bool get soundEnabled => _prefs.getBool('soundEnabled') ?? true;
  static Future<void> setSoundEnabled(bool v) => _prefs.setBool('soundEnabled', v);

  static bool get musicEnabled => _prefs.getBool('musicEnabled') ?? true;
  static Future<void> setMusicEnabled(bool v) => _prefs.setBool('musicEnabled', v);

  static bool get hapticEnabled => _prefs.getBool('hapticEnabled') ?? true;
  static Future<void> setHapticEnabled(bool v) => _prefs.setBool('hapticEnabled', v);

  static bool get remindersEnabled => _prefs.getBool('remindersEnabled') ?? true;
  static Future<void> setRemindersEnabled(bool v) => _prefs.setBool('remindersEnabled', v);
}
