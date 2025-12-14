import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/settings_service.dart';
import '../theme/app_theme.dart';

class SettingsProvider extends ChangeNotifier {
  final SettingsService _settingsService = SettingsService.instance;

  bool _isDarkTheme = true;
  bool _soundEffects = true;
  bool _vibration = true;
  bool _isInitialized = false;

  bool get isDarkTheme => _isDarkTheme;
  bool get soundEffects => _soundEffects;
  bool get vibration => _vibration;
  bool get isInitialized => _isInitialized;

  ThemeData get currentTheme => _isDarkTheme ? AppTheme.darkTheme : AppTheme.lightTheme;

  Future<void> init() async {
    await _settingsService.init();
    _loadSettings();
    _isInitialized = true;
    notifyListeners();
  }

  void _loadSettings() {
    _isDarkTheme = _settingsService.isDarkTheme;
    _soundEffects = _settingsService.soundEffects;
    _vibration = _settingsService.vibration;
  }

  Future<void> setDarkTheme(bool value) async {
    if (_isDarkTheme != value) {
      _isDarkTheme = value;
      await _settingsService.setDarkTheme(value);
      notifyListeners();
    }
  }

  Future<void> setSoundEffects(bool value) async {
    if (_soundEffects != value) {
      _soundEffects = value;
      await _settingsService.setSoundEffects(value);
      notifyListeners();
    }
  }

  Future<void> setVibration(bool value) async {
    if (_vibration != value) {
      _vibration = value;
      await _settingsService.setVibration(value);
      notifyListeners();
    }
  }

  void playSound() {
    if (_soundEffects) {
      HapticFeedback.selectionClick();
    }
  }

  void triggerVibration() {
    if (_vibration) {
      HapticFeedback.lightImpact();
    }
  }

  void triggerMediumVibration() {
    if (_vibration) {
      HapticFeedback.mediumImpact();
    }
  }

  void triggerHeavyVibration() {
    if (_vibration) {
      HapticFeedback.heavyImpact();
    }
  }
}