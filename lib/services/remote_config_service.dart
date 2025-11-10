import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
import 'dart:convert';
import '../routes/app_router.dart';
import '../screens/web_view_screen.dart';
import '../main.dart'; // For webViewOverlayKey
import 'settings_service.dart';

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
    Future.microtask(() async {
      final hasUrl = hasValidUrl;
      if (hasUrl && !_webViewShown) {
        debugPrint(
          '🚨 IMMEDIATE CHECK: Valid URL found on init, showing WebView',
        );
        final baseUrl = url;
        final finalUrl = await _buildFinalUrl(baseUrl);
        _showWebView(finalUrl);
        
        // Also check again after a delay in case Adjust attribution arrives later
        _checkAndRebuildUrlAfterDelay();
      } else {
        debugPrint(
          '⚠️ IMMEDIATE CHECK: No valid URL on init: ${getRawValue(kUrlKey)}',
        );
      }
    });
  }
  
  /// Check and rebuild URL after delay to catch Adjust attribution that arrives later
  void _checkAndRebuildUrlAfterDelay() {
    Future.delayed(Duration(seconds: 3), () async {
      if (!hasValidUrl) return;
      
      final settingsService = SettingsService();
      final adjustData = await settingsService.getAdjustAttribution();
      
      // Check if we now have Adjust values that we didn't have before
      final hasAdjustValues = adjustData.network.isNotEmpty || 
                              adjustData.campaign.isNotEmpty ||
                              adjustData.adgroup.isNotEmpty ||
                              adjustData.creative.isNotEmpty ||
                              adjustData.trackerName.isNotEmpty ||
                              adjustData.trackerToken.isNotEmpty;
      
      if (hasAdjustValues) {
        debugPrint('🔄 Adjust attribution now available, rebuilding URL...');
        final baseUrl = url;
        final finalUrl = await _buildFinalUrl(baseUrl);
        
        // Only rebuild if URL actually changed
        if (finalUrl != baseUrl) {
          debugPrint('✅ Rebuilding WebView with updated Adjust values');
          _webViewShown = false; // Reset flag to allow rebuild
          _showWebView(finalUrl);
        }
      }
    });
  }

  /// Build final URL by appending Adjust parameters (always add all, even if empty)
  Future<String> _buildFinalUrl(String baseUrl) async {
    final settingsService = SettingsService();
    final adjustData = await settingsService.getAdjustAttribution();
    
    // Build final URL by appending Adjust query parameters (always add all, even if empty)
    // Uri.parse() and replace() handle edge cases like:
    // - URLs ending with '?' (https://www.youtube.com?)
    // - URLs with existing query params (https://www.youtube.com?existing=value)
    // - URLs with no query params (https://www.youtube.com)
    final uri = Uri.parse(baseUrl);
    final queryParams = Map<String, String>.from(uri.queryParameters);

    // Always add all Adjust parameters, even if they are empty
    queryParams['source'] = adjustData.network;
    queryParams['campaign'] = adjustData.campaign;
    queryParams['adgroup'] = adjustData.adgroup;
    queryParams['creative'] = adjustData.creative;
    queryParams['trackerName'] = adjustData.trackerName;
    queryParams['trackerToken'] = adjustData.trackerToken;

    // Uri.replace() properly handles all cases:
    // - If baseUrl ends with '?', it will merge params correctly
    // - If baseUrl has existing params, it will merge them
    // - If baseUrl has no params, it will add them with '?'
    final finalUri = uri.replace(queryParameters: queryParams);
    final finalUrl = finalUri.toString();
    
    debugPrint('🔗 Final URL with Adjust params: $finalUrl');
    debugPrint('📊 Adjust data: source=${adjustData.network}, campaign=${adjustData.campaign}, adgroup=${adjustData.adgroup}, creative=${adjustData.creative}, trackerName=${adjustData.trackerName}, trackerToken=${adjustData.trackerToken}');
    
    return finalUrl;
  }

  /// Public method to rebuild URL and show WebView with updated Adjust values
  Future<void> rebuildUrlWithAdjustValues() async {
    if (!hasValidUrl) return;
    
    debugPrint('🔄 Rebuilding URL with Adjust attribution...');
    final baseUrl = url;
    final finalUrl = await _buildFinalUrl(baseUrl);
    
    if (finalUrl != baseUrl) {
      debugPrint('✅ URL changed, showing WebView with updated Adjust values');
      _webViewShown = false; // Reset flag to allow rebuild
      _showWebView(finalUrl);
    } else {
      debugPrint('⚠️ URL unchanged, no rebuild needed');
    }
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

        //step 2 & 3 -- combine data from remote config and shared preferences
        final finalUrl = await _buildFinalUrl(parsedUrl);

        
        //example of final url: 
        //https://www.youtube.com?source=adjust&campaign=adjust_campaign&adgroup=adjust_adgroup&creative=adjust_creative&trackerName=adjust_trackerName&trackerToken=adjust_trackerToken 


        if (hasValidUrl) {
          debugPrint('🌐 Valid URL after update: $finalUrl');
          _showWebView(finalUrl);
        } else {
          debugPrint('⚠️ Updated URL is not valid: $finalUrl');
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
        final finalUrl = await _buildFinalUrl(parsedUrl);
        debugPrint('🌐 Valid URL found, showing WebView: $finalUrl');
        _showWebView(finalUrl);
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
          final finalUrl = await _buildFinalUrl(parsedUrl);
          debugPrint(
            '🌐 Valid URL found after delay, showing WebView: $finalUrl',
          );
          _showWebView(finalUrl);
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
          final finalUrl = await _buildFinalUrl(parsedUrl);
          debugPrint(
            '🌐 Valid URL found after long delay, showing WebView: $finalUrl',
          );
          _showWebView(finalUrl);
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
