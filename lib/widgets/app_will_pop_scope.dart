import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// A widget that handles the back button across the app
/// to prevent "There is nothing to pop" errors
class AppWillPopScope extends StatelessWidget {
  final Widget child;
  final String? defaultRoute;

  const AppWillPopScope({
    super.key,
    required this.child,
    this.defaultRoute = '/',
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        // Check if there's something to pop in the current navigator
        if (Navigator.canPop(context)) {
          // Let the framework handle the back button
          return;
        } else {
          // If we can't pop any more and we have a default route,
          // navigate to that route
          if (defaultRoute != null) {
            context.go(defaultRoute!);
            // We handled the back button
            return;
          } else {
            // Let the system handle it (may close the app)
            return;
          }
        }
      },
      child: Directionality(textDirection: TextDirection.ltr, child: child),
    );
  }
}
