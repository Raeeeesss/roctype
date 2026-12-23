import 'package:flutter/services.dart';

/// Calm, crisp tactile haptics for voice recording start/finish and editorial polish.
abstract final class RocHaptics {
  static Future<void> tapLight() async {
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }

  static Future<void> dictationStarted() async {
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  static Future<void> polishCompleted() async {
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }
}
