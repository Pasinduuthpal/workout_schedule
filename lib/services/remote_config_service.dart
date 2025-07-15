import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
import 'dart:convert';
import '../routes/app_router.dart';
import '../screens/web_view_screen.dart';
import '../main.dart'; // For webViewOverlayKey

/// Service to handle Firebase Remote Config functionality
class RemoteConfigService {
  late final FirebaseRemoteConfig _remoteConfig;
  // Global navigator key for WebView
  static final GlobalKey<NavigatorState> webViewKey =
      GlobalKey<NavigatorState>();
  // Flag to track if WebView is already shown
  static bool _webViewShown = false;

  // Singleton pattern
  static RemoteConfigService? _instance;

  // Parameter keys
  static const String kUrlKey = 'url';

  // Private constructor
  RemoteConfigService._(this._remoteConfig) {
    // Set up listener for config updates immediately
    _setupConfigListener();
    // Check for URL immediately
    _immediatelyCheckAndShowWebView();
  }

  /// Immediately check for URL and show WebView
  void _immediatelyCheckAndShowWebView() {
    // Run this on a microtask to allow initialization to complete
    Future.microtask(() {
      final hasUrl = hasValidUrl;
      if (hasUrl && !_webViewShown) {
        debugPrint(
          '🚨 IMMEDIATE CHECK: Valid URL found on init, showing WebView',
        );
        _showWebView(url);
      } else {
        debugPrint(
          '⚠️ IMMEDIATE CHECK: No valid URL on init: ${getRawValue(kUrlKey)}',
        );
      }
    });
  }

  /// Show WebView with maximum priority
  void _showWebView(String url) {
    if (_webViewShown) {
      debugPrint('⚠️ WebView already shown, ignoring duplicate request');
      return;
    }

    debugPrint('🔴 SHOWING WEBVIEW WITH TOP PRIORITY: $url');

    // Mark as shown only after successful display
    try {
      // Try WebView overlay first - most reliable method
      if (webViewOverlayKey.currentState != null) {
        debugPrint('✅ Using WebViewOverlay for immediate display');
        webViewOverlayKey.currentState!.showWebView(url);
        _webViewShown = true;

        // Pop until root to remove other screens
        Future.delayed(Duration(milliseconds: 100), () {
          if (AppRouter.navigatorKey.currentContext != null) {
            Navigator.of(
              AppRouter.navigatorKey.currentContext!,
              rootNavigator: true,
            ).popUntil((route) => route.isFirst);
          }
        });

        return;
      }

      // If overlay not available, use direct navigation with popUntil
      if (AppRouter.navigatorKey.currentContext != null) {
        debugPrint('✅ Using direct MaterialPageRoute navigation');

        // Pop until root first
        Navigator.of(
          AppRouter.navigatorKey.currentContext!,
          rootNavigator: true,
        ).popUntil((route) => route.isFirst);

        // Then push the WebView screen as the only screen on top of root
        Navigator.of(
          AppRouter.navigatorKey.currentContext!,
          rootNavigator: true,
        ).pushReplacement(
          MaterialPageRoute(
            builder:
                (_) => MaterialApp(
                  debugShowCheckedModeBanner: false,
                  home: WebViewScreen(url: url),
                ),
          ),
        );
        _webViewShown = true;
        return;
      }

      // Last resort - try again after a delay
      Future.delayed(Duration(milliseconds: 500), () {
        debugPrint('⏱️ Trying WebView display after delay');
        if (!_webViewShown && AppRouter.navigatorKey.currentContext != null) {
          try {
            // Pop until root first
            Navigator.of(
              AppRouter.navigatorKey.currentContext!,
              rootNavigator: true,
            ).popUntil((route) => route.isFirst);

            // Then push the WebView
            Navigator.of(
              AppRouter.navigatorKey.currentContext!,
              rootNavigator: true,
            ).pushReplacement(
              MaterialPageRoute(
                builder:
                    (_) => MaterialApp(
                      debugShowCheckedModeBanner: false,
                      home: WebViewScreen(url: url),
                    ),
              ),
            );
            _webViewShown = true;
          } catch (e) {
            debugPrint('❌ Error in delayed WebView navigation: $e');
          }
        }
      });
    } catch (e) {
      debugPrint('❌ Error showing WebView: $e');
      _webViewShown = false; // Reset flag to allow retry
    }
  }

  /// Initializes the Remote Config service
  static Future<RemoteConfigService> getInstance() async {
    if (_instance == null) {
      debugPrint('🔄 Creating new RemoteConfigService instance');
      final remoteConfig = FirebaseRemoteConfig.instance;

      // Set config settings for extremely responsive updates
      await remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: Duration.zero, // Always fetch immediately
        ),
      );

      // Set default values
      await remoteConfig.setDefaults({
        kUrlKey: '', // Default empty string for URL
      });

      _instance = RemoteConfigService._(remoteConfig);

      // Try an immediate fetch right after creation
      try {
        await remoteConfig.fetchAndActivate();
        debugPrint('💡 Initial fetch done in getInstance');
      } catch (e) {
        debugPrint('⚠️ Initial fetch error in getInstance: $e');
      }
    }

    return _instance!;
  }

  /// Set up listener for config updates - using exact pattern requested
  void _setupConfigListener() {
    debugPrint('🔄 Setting up Remote Config automatic update listener');
    _remoteConfig.onConfigUpdated.listen((configUpdate) async {
      debugPrint(
        '📣 Remote config update detected with keys: ${configUpdate.updatedKeys}',
      );
      await _remoteConfig.activate();
      debugPrint('✅ New remote config activated automatically');

      // Check if URL was updated and open WebView immediately
      if (configUpdate.updatedKeys.contains(kUrlKey)) {
        debugPrint('🔑 URL key was updated, checking value');
        final parsedUrl = url;

        if (hasValidUrl) {
          debugPrint('🌐 Valid URL after update: $parsedUrl');
          _showWebView(parsedUrl);
        } else {
          debugPrint('⚠️ Updated URL is not valid: $parsedUrl');
        }
      }
    });
  }

  /// Initializes Firebase Remote Config
  Future<void> init() async {
    try {
      debugPrint('🔧 Initializing Remote Config Service');

      // Force fetch with zero minimum interval
      await _remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: Duration.zero, // Always fetch
        ),
      );

      // Set default values
      await _remoteConfig.setDefaults({kUrlKey: ''});

      debugPrint('✅ Remote Config initialized');

      // Force multiple fetch attempts with different timing
      _forceFetchWithRetries();
    } catch (e) {
      debugPrint('❌ Error initializing Remote Config: $e');
    }
  }

  /// Make multiple fetch attempts with different timing
  Future<void> _forceFetchWithRetries() async {
    // Immediate fetch
    try {
      debugPrint('🔄 Immediate fetch attempt...');
      final success = await _remoteConfig.fetchAndActivate();
      debugPrint('📣 Immediate fetch result: $success');

      final rawValue = getRawValue(kUrlKey);
      debugPrint('📦 URL after immediate fetch: "$rawValue"');

      if (hasValidUrl) {
        final parsedUrl = url;
        debugPrint('🌐 Valid URL found, showing WebView: $parsedUrl');
        _showWebView(parsedUrl);
      }
    } catch (e) {
      debugPrint('⚠️ Immediate fetch failed: $e');
    }

    // Retry after short delay
    Future.delayed(Duration(milliseconds: 500), () async {
      try {
        debugPrint('🔄 Short-delay fetch attempt...');
        await _remoteConfig.fetchAndActivate();

        if (hasValidUrl) {
          final parsedUrl = url;
          debugPrint(
            '🌐 Valid URL found after delay, showing WebView: $parsedUrl',
          );
          _showWebView(parsedUrl);
        }
      } catch (e) {
        debugPrint('⚠️ Short-delay fetch failed: $e');
      }
    });

    // Final retry after longer delay
    Future.delayed(Duration(seconds: 2), () async {
      try {
        debugPrint('🔄 Long-delay fetch attempt...');
        await _remoteConfig.fetchAndActivate();

        if (hasValidUrl) {
          final parsedUrl = url;
          debugPrint(
            '🌐 Valid URL found after long delay, showing WebView: $parsedUrl',
          );
          _showWebView(parsedUrl);
        } else {
          debugPrint('⚠️ No valid URL found after all fetch attempts');
        }
      } catch (e) {
        debugPrint('⚠️ Long-delay fetch failed: $e');
      }
    });
  }

  /// Fetches and activates remote config
  Future<bool> fetchAndActivate() async {
    debugPrint('⬇️ Fetching remote config...');
    try {
      final activated = await _remoteConfig.fetchAndActivate();
      debugPrint(
        '🔄 Remote config ${activated ? 'activated' : 'fetched but not activated'}',
      );

      // Log the URL value
      final rawValue = getRawValue(kUrlKey);
      debugPrint('📡 Raw URL config: "$rawValue"');

      final parsedUrl = url;
      debugPrint('🔗 Parsed URL: "$parsedUrl"');

      return activated;
    } catch (e) {
      debugPrint('❌ Error fetching remote config: $e');
      return false;
    }
  }

  /// Directly get the Stream of config updates
  Stream<RemoteConfigUpdate> get onConfigUpdated =>
      _remoteConfig.onConfigUpdated;

  /// Gets the raw value directly from remote config
  String getRawValue(String key) {
    final value = _remoteConfig.getString(key);
    debugPrint('📦 Raw config value for "$key": "$value"');
    return value;
  }

  /// Gets the URL from remote config
  String get url {
    final configValue = _remoteConfig.getString(kUrlKey);
    if (configValue.isEmpty) {
      debugPrint('⚠️ URL config is empty');
      return '';
    }

    try {
      debugPrint('🔍 Attempting to parse JSON: "$configValue"');
      final jsonData = jsonDecode(configValue);
      if (jsonData is Map<String, dynamic> && jsonData.containsKey('value')) {
        final urlValue = jsonData['value'].toString();
        debugPrint('✅ Successfully parsed URL: "$urlValue"');
        return urlValue;
      }
      debugPrint(
        '⚠️ JSON format doesn\'t match expected structure, returning raw value',
      );
      return configValue;
    } catch (e) {
      debugPrint('❌ Error parsing JSON for URL: $e');
      return configValue;
    }
  }

  /// Whether there is a valid URL
  bool get hasValidUrl {
    final urlValue = url;
    final hasUrl = urlValue.isNotEmpty && urlValue.startsWith('http');
    debugPrint(
      '🔍 URL validation check: "$urlValue" is ${hasUrl ? 'valid' : 'invalid'}',
    );
    return hasUrl;
  }

  /// Activate config after update
  Future<bool> activate() async {
    debugPrint('🔄 Manually activating remote config');
    final result = await _remoteConfig.activate();
    debugPrint('✅ Manual activation result: $result');
    return result;
  }
}
