import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/settings_service.dart';

class SettingsProvider with ChangeNotifier {
  final SettingsService _settingsService = SettingsService();

  UserProfile? _userProfile;
  bool _isDarkTheme = false;
  bool _isOnboardingComplete = false;
  bool _isLoading = true;

  UserProfile? get userProfile => _userProfile;
  bool get isDarkTheme => _isDarkTheme;
  bool get isOnboardingComplete => _isOnboardingComplete;
  bool get isLoading => _isLoading;

  ThemeMode get themeMode => _isDarkTheme ? ThemeMode.dark : ThemeMode.light;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _isLoading = true;
    notifyListeners();

    _userProfile = await _settingsService.getUserProfile();
    _isDarkTheme = await _settingsService.isDarkTheme();
    _isOnboardingComplete = await _settingsService.isOnboardingComplete();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    await _settingsService.saveUserProfile(profile);
    _userProfile = profile;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    await _settingsService.setOnboardingComplete();
    _isOnboardingComplete = true;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkTheme = !_isDarkTheme;
    await _settingsService.setDarkTheme(_isDarkTheme);
    notifyListeners();
  }

  Future<void> clearAllData() async {
    await _settingsService.clearAllData();
    _userProfile = null;
    _isOnboardingComplete = false;
    _isDarkTheme = false;
    notifyListeners();
  }
}
