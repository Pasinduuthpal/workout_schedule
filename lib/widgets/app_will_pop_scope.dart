import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// A widget that handles the back button across the app
/// to prevent "There is nothing to pop" errors
class AppWillPopScope extends StatelessWidget {
  final Widget child;
  final String? defaultRoute;

  const AppWillPopScope({
    Key? key,
    required this.child,
    this.defaultRoute = '/',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Check if there's something to pop in the current navigator
        if (Navigator.canPop(context)) {
          return true; // Let the framework handle the back button
        } else {
          // If we can't pop any more and we have a default route,
          // navigate to that route
          if (defaultRoute != null) {
            context.go(defaultRoute!);
            return false; // We handled the back button
          }
          return true; // Let the system handle it (may close the app)
        }
      },
      child: child,
    );
  }
}
