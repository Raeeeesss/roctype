package com.roc.type

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import android.view.inputmethod.InputMethodManager
import androidx.core.content.ContextCompat
import com.roc.type.bridge.ImeBridgeRepository
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    companion object {
        private const val IME_CHANNEL = "com.roc.type/ime_bridge"
        private const val NATIVE_SPEECH_CHANNEL = "com.roc.type/native_speech"
        const val PREFS_NAME = "roctype_keyboard_prefs"
    }

    private val mainHandler = Handler(Looper.getMainLooper())
    private var speechChannel: MethodChannel? = null
    private var speechRecognizer: SpeechRecognizer? = null
    private var isListening = false
    private var activeLocale = "en-IN"
    private var committedPrefix = ""
    private var currentSegment = ""

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, IME_CHANNEL)
        ImeBridgeRepository.activeFlutterChannel = channel

        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "openAndroidImeSettings" -> {
                    try {
                        val intent = Intent(Settings.ACTION_INPUT_METHOD_SETTINGS).apply {
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(intent)
                        result.success(true)
                    } catch (_: Throwable) {
                        result.success(false)
                    }
                }

                "showAndroidImePicker" -> {
                    val imm = getSystemService(Context.INPUT_METHOD_SERVICE) as? InputMethodManager
                    imm?.showInputMethodPicker()
                    result.success(imm != null)
                }

                "isRocKeyboardEnabled" -> {
                    val imm = getSystemService(Context.INPUT_METHOD_SERVICE) as? InputMethodManager
                    val enabled = imm?.enabledInputMethodList?.any {
                        it.packageName == packageName
                    } ?: false
                    result.success(enabled)
                }

                "syncKeyboardPreferences" -> {
                    val map = call.arguments as? Map<*, *>
                    if (map != null) {
                        val sp = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                        sp.edit().apply {
                            (map["voiceLanguage"] as? String)?.let { putString("voiceLanguage", it) }
                            (map["languageShortLabel"] as? String)?.let { putString("languageShortLabel", it) }
                            (map["keyboardHeightCode"] as? String)?.let { putString("keyboardHeightCode", it) }
                            (map["themeCode"] as? String)?.let { putString("themeCode", it) }
                            (map["showNumberRow"] as? Boolean)?.let { putBoolean("showNumberRow", it) }
                            (map["hapticKeyClick"] as? Boolean)?.let { putBoolean("hapticKeyClick", it) }
                            (map["autoCapitalize"] as? Boolean)?.let { putBoolean("autoCapitalize", it) }
                            (map["doubleSpacePeriod"] as? Boolean)?.let { putBoolean("doubleSpacePeriod", it) }
                            (map["polishEnglishGrammar"] as? Boolean)?.let { putBoolean("polishEnglishGrammar", it) }
                            apply()
                        }
                    }
                    result.success(true)
                }

                "isAndroidEmulator" -> {
                    result.success(ImeBridgeRepository.isProbablyAndroidEmulator())
                }

                else -> result.notImplemented()
            }
        }

        val sChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, NATIVE_SPEECH_CHANNEL)
        speechChannel = sChannel
        sChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "checkPermissions", "requestPermissions" -> {
                    val granted = ContextCompat.checkSelfPermission(
                        this,
                        Manifest.permission.RECORD_AUDIO
                    ) == PackageManager.PERMISSION_GRANTED
                    result.success(mapOf("micGranted" to granted, "speechGranted" to granted))
                }

                "isLocaleSupported" -> {
                    result.success(SpeechRecognizer.isRecognitionAvailable(this))
                }

                "startNativeSpeech" -> {
                    val args = call.arguments as? Map<*, *>
                    val locale = (args?.get("locale") as? String) ?: "en-IN"
                    val started = startAndroidNativeSpeech(locale)
                    result.success(mapOf("started" to started, "error" to if (started) "" else "Speech recognition unavailable"))
                }

                "stopNativeSpeech" -> {
                    val finalText = stopAndroidNativeSpeech()
                    result.success(finalText)
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun combinedTranscript(): String {
        val p = committedPrefix.trim()
        val c = currentSegment.trim()
        return when {
            p.isEmpty() -> c
            c.isEmpty() -> p
            else -> "$p $c"
        }
    }

    private fun startAndroidNativeSpeech(locale: String): Boolean {
        val hasMic = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.RECORD_AUDIO
        ) == PackageManager.PERMISSION_GRANTED
        if (!hasMic || !SpeechRecognizer.isRecognitionAvailable(this)) {
            return false
        }

        activeLocale = locale
        committedPrefix = ""
        currentSegment = ""
        isListening = true

        mainHandler.post {
            launchAndroidRecognizerSegment()
        }
        return true
    }

    private fun launchAndroidRecognizerSegment() {
        if (!isListening) return
        try {
            speechRecognizer?.destroy()
            val recognizer = SpeechRecognizer.createSpeechRecognizer(this)
            speechRecognizer = recognizer
            recognizer.setRecognitionListener(object : RecognitionListener {
                override fun onReadyForSpeech(params: Bundle?) {}
                override fun onBeginningOfSpeech() {}
                override fun onRmsChanged(rmsdB: Float) {
                    val dbfs = ((rmsdB - 2f) * 4.5f - 45f).coerceIn(-60f, 0f).toDouble()
                    speechChannel?.invokeMethod("onSpeechAmplitude", dbfs)
                }
                override fun onBufferReceived(buffer: ByteArray?) {}
                override fun onEndOfSpeech() {}

                override fun onError(error: Int) {
                    if (!isListening) return
                    if (currentSegment.isNotBlank()) {
                        committedPrefix = combinedTranscript()
                        currentSegment = ""
                    }
                    if (error == SpeechRecognizer.ERROR_SPEECH_TIMEOUT ||
                        error == SpeechRecognizer.ERROR_NO_MATCH
                    ) {
                        mainHandler.postDelayed({ launchAndroidRecognizerSegment() }, 180)
                    }
                }

                override fun onResults(results: Bundle?) {
                    val text = results
                        ?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                        ?.firstOrNull()
                        ?.trim()
                        .orEmpty()
                    if (text.isNotEmpty()) {
                        currentSegment = text
                        committedPrefix = combinedTranscript()
                        currentSegment = ""
                        speechChannel?.invokeMethod("onSpeechPartial", committedPrefix)
                    }
                    if (isListening) {
                        mainHandler.postDelayed({ launchAndroidRecognizerSegment() }, 140)
                    }
                }

                override fun onPartialResults(partialResults: Bundle?) {
                    val partial = partialResults
                        ?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                        ?.firstOrNull()
                        ?.trim()
                        .orEmpty()
                    if (partial.isNotEmpty()) {
                        currentSegment = partial
                        speechChannel?.invokeMethod("onSpeechPartial", combinedTranscript())
                    }
                }

                override fun onEvent(eventType: Int, params: Bundle?) {}
            })

            val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
                putExtra(
                    RecognizerIntent.EXTRA_LANGUAGE_MODEL,
                    RecognizerIntent.LANGUAGE_MODEL_FREE_FORM
                )
                putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true)
                putExtra(RecognizerIntent.EXTRA_LANGUAGE, activeLocale)
                putExtra(RecognizerIntent.EXTRA_LANGUAGE_PREFERENCE, activeLocale)
                putExtra(RecognizerIntent.EXTRA_ONLY_RETURN_LANGUAGE_PREFERENCE, activeLocale)
            }
            recognizer.startListening(intent)
        } catch (_: Throwable) {
            isListening = false
        }
    }

    private fun stopAndroidNativeSpeech(): String {
        isListening = false
        val finalText = combinedTranscript()
        mainHandler.post {
            try {
                speechRecognizer?.stopListening()
                speechRecognizer?.destroy()
            } catch (_: Throwable) {
            }
            speechRecognizer = null
        }
        return finalText
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        stopAndroidNativeSpeech()
        ImeBridgeRepository.activeFlutterChannel = null
        speechChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
