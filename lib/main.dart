import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:firebase_core/firebase_core.dart';
import 'models/weight_entry.dart';
//import 'models/workout_session.dart';
import 'models/workout_session_adapter.dart';
import 'providers/workout_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/weight_provider.dart';
import 'providers/workout_session_provider.dart';
import 'services/weight_service.dart';
import 'services/workout_session_service.dart';
import 'services/remote_config_service.dart';
import 'services/settings_service.dart';
import 'screens/web_view_screen.dart';
import 'routes/app_router.dart';
import 'theme/app_theme.dart';
import 'firebase_options.dart';
//import 'package:go_router/go_router.dart';

// App name constant
const String appName = 'FitFlow -- Workout Planner';

// Global key for pushing WebView overlay
final GlobalKey<WebViewOverlayState> webViewOverlayKey =
    GlobalKey<WebViewOverlayState>();

void main() async {
  // Ensure widgets are initialized before splash screen
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  debugPrint('🚀 App initialization started');

  // Set up method channel to receive Adjust attribution from native
  const MethodChannel adjustChannel = MethodChannel('com.dlgn.workout_schedule/adjust');
  adjustChannel.setMethodCallHandler((call) async {
    if (call.method == 'adjustAttribution') {
      final Map<dynamic, dynamic> data = call.arguments as Map<dynamic, dynamic>;
      debugPrint('📥 Received Adjust attribution from native: $data');
      
      // Save to Flutter's SharedPreferences to update cache
      final settingsService = SettingsService();
      await settingsService.setAdjustAttributionFromNative(
        source: data['source']?.toString() ?? '',
        campaign: data['campaign']?.toString() ?? '',
        adgroup: data['adgroup']?.toString() ?? '',
        creative: data['creative']?.toString() ?? '',
        trackerName: data['trackerName']?.toString() ?? '',
        trackerToken: data['trackerToken']?.toString() ?? '',
      );
      
      debugPrint('✅ Adjust attribution saved to Flutter SharedPreferences');
      
      // Trigger URL rebuild with new Adjust values
      try {
        final remoteConfigService = await RemoteConfigService.getInstance();
        await remoteConfigService.rebuildUrlWithAdjustValues();
      } catch (e) {
        debugPrint('⚠️ Error rebuilding URL: $e');
      }
    }
  });

  // Keep splash screen visible while initializing
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  debugPrint('🖼️ Splash screen preserved during initialization');

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.black,
    ),
  );

  // Initialize Firebase with proper error handling
  RemoteConfigService remoteConfigService;
  try {
    debugPrint('🔥 Initializing Firebase...');
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('✅ Firebase initialized successfully');

    // Initialize RemoteConfig
    debugPrint('⚙️ Getting RemoteConfigService instance...');
    remoteConfigService = await RemoteConfigService.getInstance();

    // Make sure RemoteConfig is initialized before proceeding
    await remoteConfigService.init();
    debugPrint('📱 Remote Config fully initialized and ready');
  } catch (e) {
    debugPrint('❌ Error initializing Firebase: $e');
    // Create a minimal implementation if Firebase fails
    debugPrint('⚠️ Creating fallback RemoteConfigService instance');
    remoteConfigService = await RemoteConfigService.getInstance();
  }

  // Initialize Hive
  debugPrint('📦 Initializing Hive...');
  await Hive.initFlutter();
  debugPrint('✅ Hive initialized');

  // Register weight adapter
  if (!Hive.isAdapterRegistered(1)) {
    debugPrint('📦 Registering WeightEntryAdapter');
    Hive.registerAdapter(WeightEntryAdapter());
  }

  // Register workout session adapters
  if (!Hive.isAdapterRegistered(2)) {
    debugPrint('📦 Registering ExerciseCompletionAdapter');
    Hive.registerAdapter(ExerciseCompletionAdapter());
  }

  if (!Hive.isAdapterRegistered(3)) {
    debugPrint('📦 Registering WorkoutSessionAdapter');
    Hive.registerAdapter(WorkoutSessionAdapter());
  }

  // Initialize services
  debugPrint('⚙️ Initializing WeightService...');
  final weightService = WeightService();
  await weightService.init();
  debugPrint('✅ WeightService initialized');

  debugPrint('⚙️ Initializing WorkoutSessionService...');
  final workoutSessionService = WorkoutSessionService();
  try {
    await workoutSessionService.init();
    debugPrint('✅ WorkoutSessionService initialized');
  } catch (e) {
    debugPrint('❌ Error initializing workout session service: $e');
    // Continue with the app even if there's an error, as we'll handle it in the provider
  }

  // Remove splash screen after initialization
  debugPrint('🖼️ Removing splash screen');
  FlutterNativeSplash.remove();
  debugPrint('🚀 App initialization complete, launching UI');

  runApp(
    MultiProvider(
      providers: [
        Provider<RemoteConfigService>.value(value: remoteConfigService),
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) => SettingsProvider(),
        ),
        ChangeNotifierProvider<WorkoutProvider>(
          create: (_) => WorkoutProvider(),
        ),
        ChangeNotifierProvider<WeightProvider>(
          create: (_) => WeightProvider(weightService: weightService),
        ),
        ChangeNotifierProvider<WorkoutSessionProvider>(
          create: (_) {
            debugPrint('🏋️ Creating WorkoutSessionProvider');
            final provider = WorkoutSessionProvider(
              service: workoutSessionService,
            );
            // Initialize synchronously with blocking await before returning provider
            provider.initSync();
            debugPrint('✅ WorkoutSessionProvider initialized synchronously');
            return provider;
          },
        ),
      ],
      child: WebViewOverlay(
        key: webViewOverlayKey,
        child: MyApp(
          weightService: weightService,
          workoutSessionService: workoutSessionService,
          remoteConfigService: remoteConfigService,
        ),
      ),
    ),
  );
}

/// A stateful widget that can overlay the app with a WebView
class WebViewOverlay extends StatefulWidget {
  final Widget child;

  const WebViewOverlay({super.key, required this.child});

  @override
  WebViewOverlayState createState() => WebViewOverlayState();

  static void showWebView(BuildContext context, String url) {
    final state = context.findAncestorStateOfType<WebViewOverlayState>();
    state?.showWebView(url);
  }
}

class WebViewOverlayState extends State<WebViewOverlay> {
  String? _webViewUrl;

  void showWebView(String url) {
    debugPrint('🌐 WebViewOverlay.showWebView called with URL: $url');
    setState(() {
      _webViewUrl = url;
    });
  }

  void hideWebView() {
    setState(() {
      _webViewUrl = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      textDirection: TextDirection.ltr,
      children: [
        widget.child,
        if (_webViewUrl != null)
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                home: WebViewScreen(url: _webViewUrl!),
                theme: Theme.of(context),
              ),
            ),
          ),
      ],
    );
  }
}

class MyApp extends StatelessWidget {
  final WeightService weightService;
  final WorkoutSessionService workoutSessionService;
  final RemoteConfigService remoteConfigService;

  const MyApp({
    super.key,
    required this.weightService,
    required this.workoutSessionService,
    required this.remoteConfigService,
  });

  @override
  Widget build(BuildContext context) {
    debugPrint('🏗️ Building MyApp widget');

    // Get the current theme mode from settings provider
    final settingsProvider = Provider.of<SettingsProvider>(context);
    debugPrint(
      '🎨 Current theme mode: ${settingsProvider.isDarkTheme ? 'dark' : 'light'}',
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: MaterialApp.router(
        title: appName,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode:
            settingsProvider.themeMode, // Use the theme mode from settings
        debugShowCheckedModeBanner: false,
        routerConfig: AppRouter.getRouter(context),
        builder: (context, child) {
          // Add error handling wrapper
          return Builder(
            builder: (context) {
              debugPrint('🏗️ Building app with providers');
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.noScaling),
                child: child ?? const SizedBox.shrink(),
              );
            },
          );
        },
      ),
    );
  }
}
