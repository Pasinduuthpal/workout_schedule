import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// A page that has no transition animation when pushed onto the stack.
class NoTransitionPage<T> extends CustomTransitionPage<T> {
  /// Creates a NoTransitionPage.
  NoTransitionPage({
    required Widget child,
    String? name,
    Object? arguments,
    String? restorationId,
    LocalKey? key,
  }) : super(
         child: child,
         key: key,
         name: name,
         arguments: arguments,
         restorationId: restorationId,
         transitionsBuilder: (_, __, ___, child) => child,
         transitionDuration: Duration.zero,
         reverseTransitionDuration: Duration.zero,
       );
}
