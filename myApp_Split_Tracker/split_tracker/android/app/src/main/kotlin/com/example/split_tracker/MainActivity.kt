package com.example.split_tracker

import android.speech.tts.TextToSpeech
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var speech: TextToSpeech? = null
    private var ready = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        speech = TextToSpeech(this) { status -> ready = status == TextToSpeech.SUCCESS }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "split_tracker/pace_speech")
            .setMethodCallHandler { call, result ->
                if (call.method != "speak") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val review = call.arguments as? String
                if (ready && !review.isNullOrBlank() &&
                    speech?.speak(review, TextToSpeech.QUEUE_FLUSH, null, "pace-review") == TextToSpeech.SUCCESS) {
                    result.success(null)
                } else {
                    result.error("speech_unavailable", "Speech is unavailable.", null)
                }
            }
    }

    override fun onStop() {
        speech?.stop()
        super.onStop()
    }

    override fun onDestroy() {
        ready = false
        speech?.shutdown()
        speech = null
        super.onDestroy()
    }
}
