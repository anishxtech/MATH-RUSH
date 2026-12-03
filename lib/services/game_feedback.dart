import 'package:flutter/services.dart';

import 'sound_service.dart';
import 'storage_service.dart';

/// Sound and haptic feedback that respects the user's settings.
class GameFeedback {
  const GameFeedback._();

  static StorageService get _s => StorageService.instance;

  static void _sound(Sfx sfx) {
    if (_s.soundEnabled) SoundService.play(sfx);
  }

  static void tap() {
    _sound(Sfx.tap);
    if (_s.vibrationEnabled) HapticFeedback.selectionClick();
  }

  static void correct() {
    _sound(Sfx.correct);
    if (_s.vibrationEnabled) HapticFeedback.lightImpact();
  }

  static void wrong() {
    _sound(Sfx.wrong);
    if (_s.vibrationEnabled) HapticFeedback.heavyImpact();
  }

  /// Countdown beeps (3-2-1) and the last seconds of a timed game.
  static void tick() => _sound(Sfx.tick);

  static void go() {
    _sound(Sfx.go);
    if (_s.vibrationEnabled) HapticFeedback.mediumImpact();
  }

  static void finish() {
    _sound(Sfx.finish);
    if (_s.vibrationEnabled) HapticFeedback.vibrate();
  }
}
