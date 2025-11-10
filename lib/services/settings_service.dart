import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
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

  // Get Adjust attribution data
  Future<AdjustAttributionData> getAdjustAttribution() async {
    // First try to read from native SharedPreferences via method channel
    // This bypasses Flutter's cache and gets fresh values
    try {
      const MethodChannel channel = MethodChannel('com.dlgn.workout_schedule/adjust');
      final Map<dynamic, dynamic>? nativeData = await channel.invokeMethod('getAdjustAttribution');
      
      if (nativeData != null) {
        final network = nativeData['source']?.toString() ?? '';
        final campaign = nativeData['campaign']?.toString() ?? '';
        final adgroup = nativeData['adgroup']?.toString() ?? '';
        final creative = nativeData['creative']?.toString() ?? '';
        final trackerName = nativeData['trackerName']?.toString() ?? '';
        final trackerToken = nativeData['trackerToken']?.toString() ?? '';
        
        debugPrint('🔍 Reading Adjust data from native SharedPreferences:');
        debugPrint('  - flutter.adjust_source: "$network"');
        debugPrint('  - flutter.adjust_campaign: "$campaign"');
        debugPrint('  - flutter.adjust_adgroup: "$adgroup"');
        debugPrint('  - flutter.adjust_creative: "$creative"');
        debugPrint('  - flutter.adjust_trackerName: "$trackerName"');
        debugPrint('  - flutter.adjust_trackerToken: "$trackerToken"');
        
        // Also update Flutter's SharedPreferences cache
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('flutter.adjust_source', network);
        await prefs.setString('flutter.adjust_campaign', campaign);
        await prefs.setString('flutter.adjust_adgroup', adgroup);
        await prefs.setString('flutter.adjust_creative', creative);
        await prefs.setString('flutter.adjust_trackerName', trackerName);
        await prefs.setString('flutter.adjust_trackerToken', trackerToken);
        
        return AdjustAttributionData(
          network: network,
          campaign: campaign,
          adgroup: adgroup,
          creative: creative,
          trackerName: trackerName,
          trackerToken: trackerToken,
        );
      }
    } catch (e) {
      debugPrint('⚠️ Error reading from native SharedPreferences: $e');
    }
    
    // Fallback to Flutter's SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final network = prefs.getString('flutter.adjust_source') ?? '';
    final campaign = prefs.getString('flutter.adjust_campaign') ?? '';
    final adgroup = prefs.getString('flutter.adjust_adgroup') ?? '';
    final creative = prefs.getString('flutter.adjust_creative') ?? '';
    final trackerName = prefs.getString('flutter.adjust_trackerName') ?? '';
    final trackerToken = prefs.getString('flutter.adjust_trackerToken') ?? '';
    
    debugPrint('🔍 Reading Adjust data from Flutter SharedPreferences (fallback):');
    debugPrint('  - flutter.adjust_source: "$network"');
    debugPrint('  - flutter.adjust_campaign: "$campaign"');
    debugPrint('  - flutter.adjust_adgroup: "$adgroup"');
    debugPrint('  - flutter.adjust_creative: "$creative"');
    debugPrint('  - flutter.adjust_trackerName: "$trackerName"');
    debugPrint('  - flutter.adjust_trackerToken: "$trackerToken"');
    
    return AdjustAttributionData(
      network: network,
      campaign: campaign,
      adgroup: adgroup,
      creative: creative,
      trackerName: trackerName,
      trackerToken: trackerToken,
    );
  }

  // For testing: Manually set Adjust attribution data
  Future<void> setTestAdjustAttribution({
    String network = 'facebook',
    String campaign = 'test_campaign',
    String adgroup = 'test_adgroup',
    String creative = 'test_creative',
    String trackerName = 'test_tracker',
    String trackerToken = 'test_token_123',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('flutter.adjust_source', network);
    await prefs.setString('flutter.adjust_campaign', campaign);
    await prefs.setString('flutter.adjust_adgroup', adgroup);
    await prefs.setString('flutter.adjust_creative', creative);
    await prefs.setString('flutter.adjust_trackerName', trackerName);
    await prefs.setString('flutter.adjust_trackerToken', trackerToken);
    debugPrint('✅ Test Adjust attribution data saved');
  }
  
  // Save Adjust attribution from native (via method channel)
  Future<void> setAdjustAttributionFromNative({
    required String source,
    required String campaign,
    required String adgroup,
    required String creative,
    required String trackerName,
    required String trackerToken,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('flutter.adjust_source', source);
    await prefs.setString('flutter.adjust_campaign', campaign);
    await prefs.setString('flutter.adjust_adgroup', adgroup);
    await prefs.setString('flutter.adjust_creative', creative);
    await prefs.setString('flutter.adjust_trackerName', trackerName);
    await prefs.setString('flutter.adjust_trackerToken', trackerToken);
    debugPrint('✅ Adjust attribution saved from native: source=$source, trackerToken=$trackerToken');
  }
}

// Class to hold Adjust attribution data
class AdjustAttributionData {
  final String network;
  final String campaign;
  final String adgroup;
  final String creative;
  final String trackerName;
  final String trackerToken;

  AdjustAttributionData({
    required this.network,
    required this.campaign,
    required this.adgroup,
    required this.creative,
    required this.trackerName,
    required this.trackerToken,
  });
}
