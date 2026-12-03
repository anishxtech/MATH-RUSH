package com.anishxtech.mathrush

import android.media.AudioAttributes
import android.media.SoundPool
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Plays short sound effects for the Dart side through a MethodChannel.
 *
 * SoundPool is Android's low-latency player for short clips, so no
 * third-party Flutter audio package is needed.
 */
class MainActivity : FlutterActivity() {
    private var soundPool: SoundPool? = null
    private val sounds = mutableMapOf<String, Int>()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val pool = SoundPool.Builder()
            .setMaxStreams(4)
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_GAME)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build(),
            )
            .build()
        soundPool = pool

        sounds["correct"] = pool.load(this, R.raw.correct, 1)
        sounds["wrong"] = pool.load(this, R.raw.wrong, 1)
        sounds["tick"] = pool.load(this, R.raw.tick, 1)
        sounds["go"] = pool.load(this, R.raw.go, 1)
        sounds["finish"] = pool.load(this, R.raw.finish, 1)
        sounds["tap"] = pool.load(this, R.raw.tap, 1)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "play" -> {
                        val id = sounds[call.arguments as? String]
                        if (id != null) soundPool?.play(id, 1f, 1f, 1, 0, 1f)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        soundPool?.release()
        soundPool = null
        super.onDestroy()
    }

    companion object {
        private const val CHANNEL = "com.anishxtech.mathrush/sound"
    }
}
