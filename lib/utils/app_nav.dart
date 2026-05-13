import 'package:flutter/material.dart';

/// Safe navigation utilities for Flutter Web + Mobile.
/// On web, Navigator.pop() when stack is empty causes a blank white page.
/// Use these methods instead of calling Navigator directly.
class AppNav {
  /// Safely pops the current route.
  /// If there's nothing to pop (web/stack empty), navigates to [fallback] instead.
  static void back(BuildContext context, {String fallback = '/home'}) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, fallback);
    }
  }

  /// Safely pops with a result value.
  static void backWithResult(BuildContext context, dynamic result,
      {String fallback = '/home'}) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context, result);
    } else {
      Navigator.pushReplacementNamed(context, fallback);
    }
  }

  /// Navigate to admin back (fallback to admin dashboard).
  static void adminBack(BuildContext context) {
    back(context, fallback: '/admin/dashboard');
  }
}
