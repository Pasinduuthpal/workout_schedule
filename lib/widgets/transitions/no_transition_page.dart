import 'package:go_router/go_router.dart';

/// A page that has no transition animation when pushed onto the stack.
class NoTransitionPage<T> extends CustomTransitionPage<T> {
  /// Creates a NoTransitionPage.
  NoTransitionPage({
    required super.child,
    super.name,
    super.arguments,
    super.restorationId,
    super.key,
  }) : super(
         transitionsBuilder: (_, __, ___, child) => child,
         transitionDuration: Duration.zero,
         reverseTransitionDuration: Duration.zero,
       );
}
