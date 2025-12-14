import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _themeKey = 'isDarkTheme';
  static const String _soundEffectsKey = 'soundEffects';
  static const String _vibrationKey = 'vibration';

  static SettingsService? _instance;
  static SettingsService get instance => _instance ??= SettingsService._();
  
  SettingsService._();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  bool get isDarkTheme => _prefs?.getBool(_themeKey) ?? true;
  
  Future<void> setDarkTheme(bool value) async {
    await _prefs?.setBool(_themeKey, value);
  }

  bool get soundEffects => _prefs?.getBool(_soundEffectsKey) ?? true;
  
  Future<void> setSoundEffects(bool value) async {
    await _prefs?.setBool(_soundEffectsKey, value);
  }

  bool get vibration => _prefs?.getBool(_vibrationKey) ?? true;
  
  Future<void> setVibration(bool value) async {
    await _prefs?.setBool(_vibrationKey, value);
  }

  Map<String, bool> getAllSettings() {
    return {
      'isDarkTheme': isDarkTheme,
      'soundEffects': soundEffects,
      'vibration': vibration,
    };
  }
}