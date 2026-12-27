package com.vesperiumgame.vesperium

import android.media.AudioManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var audio: GameAudio? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        // Tells the game where its private folder is, for save files.
        MethodChannel(messenger, "vesperium/files").setMethodCallHandler { call, result ->
            if (call.method == "privateFolder") {
                result.success(applicationContext.filesDir.path)
            } else {
                result.notImplemented()
            }
        }
        // The volume keys change the game's sound even while it is silent.
        volumeControlStream = AudioManager.STREAM_MUSIC
        audio = GameAudio(applicationContext).also {
            MethodChannel(messenger, "vesperium/audio").setMethodCallHandler(it)
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        audio?.release()
        audio = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
