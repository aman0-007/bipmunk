package com.bipmunk.app

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import android.os.Handler
import android.os.Looper
import android.os.VibrationEffect
import android.os.Vibrator
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.math.PI
import kotlin.math.min
import kotlin.math.sin

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // lib/data/signal.dart is the other side.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "bipmunk/signal")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "beep" -> result.success(beep())
                    "buzz" -> result.success(buzz())
                    else -> result.notImplemented()
                }
            }
    }

    /** The beep of a till. It is made here, so the app needs no sound file. */
    private fun beep() {
        val rate = 44_100
        val length = rate * BEEP_MS / 1000
        val fade = rate * 5 / 1000 // Without it, the start and the end would click.
        val samples = ShortArray(length) { i ->
            val loudness = min(1.0, min(i, length - 1 - i) / fade.toDouble())
            (sin(2 * PI * BEEP_HZ * i / rate) * loudness * 0.6 * Short.MAX_VALUE).toInt().toShort()
        }
        val track = AudioTrack.Builder()
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build()
            )
            .setAudioFormat(
                AudioFormat.Builder()
                    .setSampleRate(rate)
                    .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                    .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                    .build()
            )
            .setTransferMode(AudioTrack.MODE_STATIC)
            .setBufferSizeInBytes(length * 2)
            .build()
        track.write(samples, 0, length)
        track.play()
        Handler(Looper.getMainLooper()).postDelayed(track::release, 1_000)
    }

    private fun buzz() {
        // VibratorManager, which replaces this, needs Android 12.
        @Suppress("DEPRECATION")
        val vibrator = getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
        vibrator.vibrate(VibrationEffect.createWaveform(longArrayOf(0, 120, 90, 180), -1))
    }

    private companion object {
        const val BEEP_HZ = 2_000
        const val BEEP_MS = 130
    }
}
