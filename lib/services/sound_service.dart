import 'package:flutter/services.dart';

/// The sound effects bundled in android/app/src/main/res/raw.
enum Sfx { correct, wrong, tick, go, finish, tap }

/// Plays sound effects through a platform channel to Android's SoundPool
/// (see MainActivity.kt).
class SoundService {
  const SoundService._();

  static const _channel = MethodChannel('com.anishxtech.mathrush/sound');

  /// Fire-and-forget. Never throws: if the native side is missing (in tests
  /// or on other platforms) the game simply stays silent.
  static Future<void> play(Sfx sfx) async {
    try {
      await _channel.invokeMethod<void>('play', sfx.name);
    } on MissingPluginException {
      // No native handler (tests / unsupported platform).
    } on PlatformException {
      // Ignore audio errors: sound is never critical to gameplay.
    }
  }
}
