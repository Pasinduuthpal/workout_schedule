import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../screens/main_screen.dart';
import '../screens/workout_tracking_screen.dart';
import '../screens/workout_history_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/welcome_screen.dart';

import '../screens/web_view_screen.dart';
import '../providers/workout_session_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/transitions/no_transition_page.dart' as custom_transitions;
import '../widgets/app_will_pop_scope.dart';

/// Handles app routing
class AppRouter {
  // Global navigation key for accessing navigation from anywhere
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  // Get the router with routes
  static GoRouter getRouter(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(
      context,
      listen: false,
    );

    return GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: '/',
      debugLogDiagnostics: true,

      // Initial redirect handler
      redirect: (context, state) {
        // Check if providers are ready
        final workoutSessionProvider = Provider.of<WorkoutSessionProvider>(
          context,
          listen: false,
        );

        // Wait for settings to load before deciding where to go
        if (settingsProvider.isLoading) {
          return null;
        }

        // Check if onboarding is complete
        final bool isOnboardingComplete = settingsProvider.isOnboardingComplete;

        // If onboarding is not complete, redirect to welcome screen
        if (!isOnboardingComplete) {
          // Only redirect to welcome if not already there
          if (state.uri.path != '/welcome') {
            return '/welcome';
          }
          return null;
        }

        // Profile screen shouldn't be affected by session provider initialization
        if (state.uri.path == '/profile') {
          return null;
        }

        // For other routes, ensure the session provider is initialized
        if (!workoutSessionProvider.initialized) {
          // If trying to access a route that needs session provider, but it's not ready,
          // allow profile, welcome or home screen
          if (state.uri.path != '/' &&
              state.uri.path != '/welcome' &&
              state.uri.path != '/profile') {
            return '/';
          }
        }

        // Check if the user has a profile
        final hasProfile = settingsProvider.userProfile != null;
        if (!hasProfile && state.uri.path != '/profile') {
          return '/profile';
        }

        // If on welcome screen but onboarding is complete, redirect to home
        if (state.uri.path == '/welcome' &&
            isOnboardingComplete &&
            hasProfile) {
          return '/';
        }

        return null;
      },

      routes: [
        // Main screen route
        GoRoute(
          path: '/',
          name: 'home',
          builder: (context, state) => const MainScreen(),
        ),

        // Welcome screen route
        GoRoute(
          path: '/welcome',
          pageBuilder:
              (context, state) => custom_transitions.NoTransitionPage(
                key: state.pageKey,
                child: const WelcomeScreen(),
              ),
        ),

        // Profile screen route
        GoRoute(
          path: '/profile',
          pageBuilder: (context, state) {
            final isEditing =
                state.extra != null &&
                (state.extra as Map).containsKey('isEditing') &&
                (state.extra as Map)['isEditing'] == true;

            return custom_transitions.NoTransitionPage(
              key: state.pageKey,
              child: ProfileScreen(isEditing: isEditing),
            );
          },
        ),

        // Workout tracking screen
        GoRoute(
          path: '/workout/:sessionId',
          name: 'workout',
          pageBuilder: (context, state) {
            final sessionId = state.pathParameters['sessionId'] ?? '';

            return custom_transitions.NoTransitionPage(
              key: state.pageKey,
              child: AppWillPopScope(
                defaultRoute: '/',
                child: WorkoutTrackingScreen(sessionId: sessionId),
              ),
            );
          },
          redirect: (context, state) {
            final sessionId = state.pathParameters['sessionId'] ?? '';
            if (sessionId.isEmpty) {
              return '/';
            }

            final workoutSessionProvider = Provider.of<WorkoutSessionProvider>(
              context,
              listen: false,
            );

            if (!workoutSessionProvider.initialized) {
              // If provider is not initialized yet, wait on the home screen
              return '/';
            }

            // Check if the session exists
            final sessionExists = workoutSessionProvider.allSessions.any(
              (session) => session.id == sessionId,
            );

            if (!sessionExists) {
              return '/';
            }

            return null;
          },
        ),

        // Workout history screen
        GoRoute(
          path: '/history',
          name: 'history',
          pageBuilder:
              (context, state) => custom_transitions.NoTransitionPage(
                key: state.pageKey,
                child: AppWillPopScope(
                  defaultRoute: '/',
                  child: const WorkoutHistoryScreen(),
                ),
              ),
        ),

        // WebView screen route
        GoRoute(
          path: '/webview',
          name: 'webview',
          builder: (context, state) {
            // Support both path parameters and extra arguments
            final url = _getUrlFromState(state);
            debugPrint('🌐 WebView route called with URL: $url');
            return WebViewScreen(url: url);
          },
        ),
      ],
      errorBuilder: (context, state) {
        return Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  'Page not found: ${state.uri.path}',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.go('/'),
                  child: const Text('Go Home'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Extract URL from state, supporting multiple parameter methods
  static String _getUrlFromState(GoRouterState state) {
    // Try extra first
    final extraMap = state.extra as Map<String, dynamic>?;
    if (extraMap != null && extraMap.containsKey('url')) {
      return extraMap['url'] as String? ?? '';
    }

    // Try parameters next
    try {
      final params = state.pathParameters;
      if (params.containsKey('url')) {
        return params['url'] ?? '';
      }
    } catch (e) {
      debugPrint('Error extracting URL from params: $e');
    }

    // Try named arguments
    try {
      final args = state.uri.queryParameters;
      if (args.containsKey('url')) {
        return args['url'] ?? '';
      }
    } catch (e) {
      debugPrint('Error extracting URL from query parameters: $e');
    }

    // Finally try direct state.extra string
    if (state.extra is String) {
      return state.extra as String;
    }

    return '';
  }

  /// Navigate to WebView from anywhere in the app
  static void navigateToWebView(String url) {
    debugPrint('🚀 AppRouter.navigateToWebView called with URL: $url');
    if (navigatorKey.currentContext != null) {
      try {
        // Use GoRouter directly
        GoRouter.of(
          navigatorKey.currentContext!,
        ).pushNamed('webview', extra: {'url': url});
      } catch (e) {
        debugPrint('❌ Error navigating via named route: $e');
        try {
          GoRouter.of(
            navigatorKey.currentContext!,
          ).push('/webview', extra: {'url': url});
        } catch (e) {
          debugPrint('❌ Error navigating via path: $e');
          // Last resort - direct navigation
          Navigator.of(
            navigatorKey.currentContext!,
          ).push(MaterialPageRoute(builder: (_) => WebViewScreen(url: url)));
        }
      }
    } else {
      debugPrint('❌ No navigator context available for navigation');
    }
  }
}
