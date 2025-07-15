import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum SlideDirection { fromBottom, fromTop, fromLeft, fromRight }

class SlideTransitionPage extends CustomTransitionPage<void> {
  SlideTransitionPage({
    required super.key,
    required super.child,
    super.name,
    super.arguments,
    super.restorationId,
    SlideDirection direction = SlideDirection.fromRight,
  }) : super(
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           late final Offset begin;

           switch (direction) {
             case SlideDirection.fromBottom:
               begin = const Offset(0, 1);
               break;
             case SlideDirection.fromTop:
               begin = const Offset(0, -1);
               break;
             case SlideDirection.fromLeft:
               begin = const Offset(-1, 0);
               break;
             case SlideDirection.fromRight:
               begin = const Offset(1, 0);
               break;
           }

           return SlideTransition(
             position: animation.drive(
               Tween<Offset>(
                 begin: begin,
                 end: Offset.zero,
               ).chain(CurveTween(curve: Curves.easeOutCubic)),
             ),
             child: child,
           );
         },
         transitionDuration: const Duration(milliseconds: 350),
         reverseTransitionDuration: const Duration(milliseconds: 250),
       );
}
