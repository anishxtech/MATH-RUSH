import 'package:flutter/services.dart';

import 'storage_service.dart';

/// Sound and haptic feedback that respects the user's settings.
class GameFeedback {
  const GameFeedback._();

  static StorageService get _s => StorageService.instance;

  static void tap() {
    if (_s.soundEnabled) SystemSound.play(SystemSoundType.click);
    if (_s.vibrationEnabled) HapticFeedback.selectionClick();
  }

  static void correct() {
    if (_s.soundEnabled) SystemSound.play(SystemSoundType.click);
    if (_s.vibrationEnabled) HapticFeedback.lightImpact();
  }

  static void wrong() {
    if (_s.soundEnabled) SystemSound.play(SystemSoundType.alert);
    if (_s.vibrationEnabled) HapticFeedback.heavyImpact();
  }

  static void finish() {
    if (_s.soundEnabled) SystemSound.play(SystemSoundType.alert);
    if (_s.vibrationEnabled) HapticFeedback.vibrate();
  }
}
