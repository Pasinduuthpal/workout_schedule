import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';
import 'package:flutter/foundation.dart';

class SettingsService {
  static const String _profileKey = 'user_profile';
  static const String _themeKey = 'dark_theme';
  static const String _onboardingCompleteKey = 'onboarding_complete';

  // Save user profile
  Future<void> saveUserProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  // Get user profile
  Future<UserProfile?> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final profileJson = prefs.getString(_profileKey);

    if (profileJson == null) {
      return null;
    }

    try {
      final Map<String, dynamic> profileData = jsonDecode(profileJson);
      return UserProfile(
        name: profileData['name'] ?? 'User',
        age: profileData['age'],
        gender: profileData['gender'] ?? 'Male',
        fitnessLevel: profileData['fitnessLevel'],
        fitnessGoal: profileData['fitnessGoal'],
        equipment: profileData['equipment'],
        workoutDaysPerWeek: profileData['workoutDaysPerWeek'] ?? 3,
      );
    } catch (e) {
      debugPrint('Error parsing user profile: $e');
      return null;
    }
  }

  // Save theme preference
  Future<void> setDarkTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, isDark);
  }

  // Get theme preference
  Future<bool> isDarkTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_themeKey) ?? false;
  }

  // Mark onboarding as complete
  Future<void> setOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingCompleteKey, true);
  }

  // Check if onboarding is complete
  Future<bool> isOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingCompleteKey) ?? false;
  }

  // Clear all app data
  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
