package com.vesperiumgame.vesperium

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.SoundPool
import android.os.Handler
import android.os.Looper
import io.flutter.FlutterInjector
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Plays the game's sounds: ambience that fades from one to the next, and short
 * effects. Everything runs on the main thread, where Flutter calls it.
 */
class GameAudio(context: Context) :
    MethodChannel.MethodCallHandler,
    AudioManager.OnAudioFocusChangeListener {

    /** One ambience. During a change there are two, one rising, one falling. */
    private class Layer(val asset: String) {
        val player = MediaPlayer()
        var isPrepared = false
        var isLeaving = false
        var level = 0f
    }

    private val assets = context.applicationContext.assets
    private val manager =
        context.applicationContext.getSystemService(Context.AUDIO_SERVICE) as AudioManager
    private val attributes = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_GAME)
        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
        .build()
    private val pool = SoundPool.Builder()
        .setMaxStreams(6)
        .setAudioAttributes(attributes)
        .build()
    private val effects = HashMap<String, Int>()
    private val layers = ArrayList<Layer>()
    private val clock = Handler(Looper.getMainLooper())
    private val step = Runnable { fade() }

    private var volume = 0f
    private var isAsleep = false
    private var hasFocus = false

    /** Whether the player is listening to something else, which is left alone. */
    private var isYielding = manager.isMusicActive

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "load" -> call.arguments<List<String>>()?.forEach(::loadEffect)
                "ambience" -> {
                    volume = level(call.argument<Double>("volume"))
                    changeTo(call.argument<String>("asset"))
                }
                "ambienceVolume" -> {
                    volume = level(call.arguments as? Double)
                    layers.forEach(::applyLevel)
                }
                "effect" -> {
                    val loudness = level(call.argument<Double>("volume"))
                    val sound = call.argument<String>("asset")?.let { effects[it] }
                    if (sound != null) pool.play(sound, loudness, loudness, 1, 0, 1f)
                }
                "sleep" -> sleep()
                "wake" -> wake()
                else -> return result.notImplemented()
            }
            result.success(null)
        } catch (error: Exception) {
            result.error("audio", error.message, null)
        }
    }

    private fun level(value: Double?): Float =
        (value ?: 0.0).coerceIn(0.0, 1.0).toFloat()

    private fun open(asset: String) = assets.openFd(
        FlutterInjector.instance().flutterLoader().getLookupKeyForAsset(asset)
    )

    private fun loadEffect(asset: String) {
        if (asset in effects) return
        open(asset).use { effects[asset] = pool.load(it, 1) }
    }

    private fun changeTo(asset: String?) {
        layers.forEach { it.isLeaving = it.asset != asset }
        if (asset != null && layers.none { it.asset == asset }) {
            val layer = Layer(asset)
            try {
                open(asset).use {
                    layer.player.setDataSource(it.fileDescriptor, it.startOffset, it.length)
                }
                layer.player.setAudioAttributes(attributes)
                layer.player.isLooping = true
                layer.player.setOnPreparedListener {
                    layer.isPrepared = true
                    applyLevel(layer)
                    if (mayPlay()) it.start()
                }
                layer.player.setOnErrorListener { _, _, _ ->
                    if (layers.remove(layer)) layer.player.release()
                    true
                }
                layer.player.prepareAsync()
            } catch (error: Exception) {
                layer.player.release()
                throw error
            }
            layers.add(layer)
        }
        if (asset != null && !isAsleep) takeFocus()
        fadeAgain()
    }

    private fun mayPlay() = !isAsleep && hasFocus

    private fun applyLevel(layer: Layer) {
        if (!layer.isPrepared) return
        // Equal power, so that the middle of a change is no quieter.
        val gain = Math.sin(layer.level * Math.PI / 2).toFloat() * volume
        layer.player.setVolume(gain, gain)
    }

    private fun fadeAgain() {
        clock.removeCallbacks(step)
        if (!isAsleep) clock.post(step)
    }

    private fun fade() {
        val change = STEP_MS / FADE_MS
        var isMoving = false
        val each = layers.iterator()
        while (each.hasNext()) {
            val layer = each.next()
            if (layer.isLeaving) {
                layer.level -= change
                if (layer.level <= 0f) {
                    each.remove()
                    layer.player.release()
                    continue
                }
                isMoving = true
            } else if (layer.level < 1f) {
                // One that is still being read must not rise unheard.
                if (layer.isPrepared) layer.level = minOf(1f, layer.level + change)
                isMoving = true
            }
            applyLevel(layer)
        }
        if (isMoving) {
            clock.postDelayed(step, STEP_MS.toLong())
        } else if (layers.isEmpty()) {
            giveUpFocus()
        }
    }

    private fun sleep() {
        isAsleep = true
        clock.removeCallbacks(step)
        pauseAll()
        pool.autoPause()
        giveUpFocus()
    }

    private fun wake() {
        isAsleep = false
        isYielding = manager.isMusicActive
        pool.autoResume()
        if (layers.isEmpty()) return
        takeFocus()
        startAll()
        fadeAgain()
    }

    private fun pauseAll() = layers.forEach {
        if (it.isPrepared && it.player.isPlaying) it.player.pause()
    }

    private fun startAll() {
        if (!mayPlay()) return
        layers.forEach { if (it.isPrepared && !it.player.isPlaying) it.player.start() }
    }

    // The newer way to ask needs Android 8, and the game runs from Android 7.
    @Suppress("DEPRECATION")
    private fun takeFocus() {
        if (hasFocus || isYielding) return
        hasFocus = manager.requestAudioFocus(
            this, AudioManager.STREAM_MUSIC, AudioManager.AUDIOFOCUS_GAIN
        ) == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
    }

    @Suppress("DEPRECATION")
    private fun giveUpFocus() {
        manager.abandonAudioFocus(this)
        hasFocus = false
    }

    /** Falls silent for a call, and until the next visit for another player. */
    override fun onAudioFocusChange(change: Int) {
        when (change) {
            AudioManager.AUDIOFOCUS_GAIN -> {
                hasFocus = true
                startAll()
            }
            AudioManager.AUDIOFOCUS_LOSS,
            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT -> {
                hasFocus = false
                if (change == AudioManager.AUDIOFOCUS_LOSS) isYielding = true
                pauseAll()
            }
        }
    }

    fun release() {
        clock.removeCallbacks(step)
        layers.forEach { it.player.release() }
        layers.clear()
        pool.release()
        giveUpFocus()
    }

    private companion object {
        const val STEP_MS = 40f
        const val FADE_MS = 1600f
    }
}
