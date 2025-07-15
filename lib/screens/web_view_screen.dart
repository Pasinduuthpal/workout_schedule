import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter/services.dart';

class WebViewScreen extends StatefulWidget {
  final String url;

  const WebViewScreen({Key? key, required this.url}) : super(key: key);

  @override
  _WebViewScreenState createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late WebViewController controller;
  bool isLoading = true;
  bool isDarkMode = false;

  @override
  void initState() {
    super.initState();
    // Set system UI to fullscreen
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    debugPrint('🌐 WebViewScreen initialized with URL: ${widget.url}');

    controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setBackgroundColor(Colors.transparent)
          ..setNavigationDelegate(
            NavigationDelegate(
              onPageStarted: (String url) {
                debugPrint('🔄 WebView loading started: $url');
                setState(() {
                  isLoading = true;
                });
              },
              onPageFinished: (String url) {
                debugPrint('✅ WebView loading finished: $url');
                setState(() {
                  isLoading = false;
                });
                // Initialize with current theme
                _checkAndApplyTheme();
              },
              onWebResourceError: (WebResourceError error) {
                debugPrint(
                  '❌ WebView error: ${error.errorCode} - ${error.description}',
                );
                debugPrint('  URL with error: ${error.url ?? 'unknown'}');
              },
            ),
          )
          ..loadRequest(Uri.parse(widget.url));

    debugPrint('🌐 WebView controller configured and URL load requested');
  }

  // Check current device theme and apply it
  void _checkAndApplyTheme() {
    final brightness = MediaQuery.platformBrightnessOf(context);
    setState(() {
      isDarkMode = brightness == Brightness.dark;
    });
    _applyTheme();
  }

  // Toggle dark mode independent of app settings
  // void _toggleDarkMode() {
  //   setState(() {
  //     isDarkMode = !isDarkMode;
  //   });
  //   _applyTheme();
  // }

  // Apply theme to WebView content
  void _applyTheme() {
    debugPrint('🎨 Applying ${isDarkMode ? 'dark' : 'light'} theme to WebView');

    try {
      if (isDarkMode) {
        // Inject dark mode CSS
        controller.runJavaScript('''
          (function() {
            // Remove any existing theme styles
            const existingStyle = document.getElementById('flutter-dark-theme');
            if (existingStyle) {
              existingStyle.remove();
            }
            
            // Create and add dark theme styles
            const style = document.createElement('style');
            style.id = 'flutter-dark-theme';
            style.textContent = `
              html, body { 
                background-color: #121212 !important;
                color: #FFFFFF !important;
              }
              a { color: #BB86FC !important; }
              img { opacity: 0.85; }
              
              /* Forms */
              input, textarea, select, button { 
                background-color: #333333 !important;
                color: #FFFFFF !important;
                border-color: #555555 !important;
              }
              
              /* Common UI elements */
              div, p, span, li, td, th {
                color: #FFFFFF !important;
              }
              
              /* Headers */
              h1, h2, h3, h4, h5, h6 {
                color: #BB86FC !important;
              }
              
              /* Containers and cards */
              nav, header, footer, aside, article, section, main {
                background-color: #1E1E1E !important;
                color: #FFFFFF !important;
              }
              
              /* Tables */
              table, tr, td, th {
                border-color: #555555 !important;
              }
              th {
                background-color: #333333 !important;
              }
              tr:nth-child(even) {
                background-color: #2A2A2A !important;
              }
            `;
            document.head.appendChild(style);
            console.log("Dark mode applied via JavaScript");
          })();
        ''');
      } else {
        // Remove dark mode styles
        controller.runJavaScript('''
          (function() {
            const darkThemeStyle = document.getElementById('flutter-dark-theme');
            if (darkThemeStyle) {
              darkThemeStyle.remove();
              console.log("Dark mode removed via JavaScript");
            }
          })();
        ''');
      }
    } catch (e) {
      debugPrint('❌ Error applying theme: $e');
    }
  }

  @override
  void dispose() {
    // Restore system UI when WebView is closed
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      // When back button is pressed, exit the app
      onWillPop: () async {
        debugPrint('🔙 Back button pressed, exiting application');
        // Exit the application
        SystemNavigator.pop();
        return false; // Won't actually return since we're exiting the app
      },
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Scaffold(
          body: Stack(
            children: [
              WebViewWidget(controller: controller),
              if (isLoading)
                Center(
                  child: CircularProgressIndicator(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
            ],
          ),
          // floatingActionButton: FloatingActionButton(
          //   onPressed: _toggleDarkMode,
          //   tooltip:
          //       isDarkMode ? 'Switch to Light Mode' : 'Switch to Dark Mode',
          //   backgroundColor: Theme.of(context).colorScheme.primary,
          //   child: Icon(
          //     isDarkMode ? Icons.light_mode : Icons.dark_mode,
          //     color: Theme.of(context).colorScheme.onPrimary,
          //   ),
          // ),
        ),
      ),
    );
  }
}
