package com.roc.type.ime

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import androidx.core.content.ContextCompat
import kotlin.math.cos
import kotlin.math.ln
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sqrt

/**
 * Safe 16kHz mono 16-bit PCM capture + live RMS symmetric waveform driver +
 * on-device speech recognition hook inside `RocTypeImeService`, with instant
 * microphone hardware release on `Finish` or `onFinishInputView()`.
 */
class ImeAudioCapture(private val context: Context) {

    companion object {
        const val SAMPLE_RATE = 16000
        const val BAR_COUNT = 40
    }

    private val mainHandler = Handler(Looper.getMainLooper())
    private val halfBars = FloatArray(BAR_COUNT / 2) { 0.12f }

    @Volatile
    private var isCapturing = false
    private var audioRecord: AudioRecord? = null
    private var captureThread: Thread? = null
    private var speechRecognizer: SpeechRecognizer? = null

    fun hasRecordPermission(): Boolean {
        return ContextCompat.checkSelfPermission(
            context,
            Manifest.permission.RECORD_AUDIO
        ) == PackageManager.PERMISSION_GRANTED
    }

    @SuppressLint("MissingPermission")
    fun startCapture(
        languageBcp47: String = "auto",
        onWaveformFrame: (FloatArray, Float) -> Unit,
        onPartialTranscript: (String) -> Unit,
        onFinalTranscript: (String) -> Unit,
        onPermissionMissing: () -> Unit,
    ): Boolean {
        if (!hasRecordPermission()) {
            onPermissionMissing()
            return false
        }
        if (isCapturing) return true

        val minBuf = AudioRecord.getMinBufferSize(
            SAMPLE_RATE,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT
        )
        if (minBuf <= 0) return false

        val record = try {
            AudioRecord(
                MediaRecorder.AudioSource.VOICE_RECOGNITION,
                SAMPLE_RATE,
                AudioFormat.CHANNEL_IN_MONO,
                AudioFormat.ENCODING_PCM_16BIT,
                max(minBuf, SAMPLE_RATE / 5 * 2)
            )
        } catch (_: Throwable) {
            return false
        }

        if (record.state != AudioRecord.STATE_INITIALIZED) {
            record.release()
            return false
        }

        audioRecord = record
        isCapturing = true

        try {
            record.startRecording()
        } catch (_: Throwable) {
            isCapturing = false
            record.release()
            audioRecord = null
            return false
        }

        captureThread = Thread({
            val shortBuf = ShortArray(512)
            while (isCapturing) {
                val read = try {
                    record.read(shortBuf, 0, shortBuf.size)
                } catch (_: Throwable) {
                    -1
                }
                if (read > 0) {
                    var sumSq = 0.0
                    for (i in 0 until read) {
                        val norm = shortBuf[i] / 32768.0
                        sumSq += norm * norm
                    }
                    val rms = sqrt(sumSq / read)
                    val dbfs = if (rms > 1e-5) {
                        (20.0 * (ln(rms) / ln(10.0))).coerceIn(-60.0, 0.0)
                    } else {
                        -60.0
                    }
                    val normLevel = (((dbfs + 55.0) / 50.0).coerceIn(0.0, 1.0)).toFloat()
                    val bars = buildSymmetricBars(normLevel)
                    mainHandler.post {
                        if (isCapturing) {
                            onWaveformFrame(bars, normLevel)
                        }
                    }
                }
            }
        }, "RocTypeImeAudioThread").also { it.start() }

        startOnDeviceRecognizerOnMain(languageBcp47, onPartialTranscript, onFinalTranscript)
        return true
    }

    /**
     * Releases hardware `AudioRecord` and `SpeechRecognizer` immediately so
     * cellular calls and WhatsApp voice notes never hit microphone contention.
     */
    fun stopAndRelease() {
        isCapturing = false
        try {
            captureThread?.join(120)
        } catch (_: InterruptedException) {
        }
        captureThread = null

        val rec = audioRecord
        audioRecord = null
        if (rec != null) {
            try {
                if (rec.recordingState == AudioRecord.RECORDSTATE_RECORDING) {
                    rec.stop()
                }
            } catch (_: Throwable) {
            }
            try {
                rec.release()
            } catch (_: Throwable) {
            }
        }

        mainHandler.post {
            try {
                speechRecognizer?.stopListening()
                speechRecognizer?.destroy()
            } catch (_: Throwable) {
            }
            speechRecognizer = null
        }
    }

    private fun startOnDeviceRecognizerOnMain(
        languageBcp47: String,
        onPartialTranscript: (String) -> Unit,
        onFinalTranscript: (String) -> Unit,
    ) {
        mainHandler.post {
            if (!isCapturing || !SpeechRecognizer.isRecognitionAvailable(context)) {
                return@post
            }
            try {
                speechRecognizer?.destroy()
                val sr = SpeechRecognizer.createSpeechRecognizer(context)
                sr.setRecognitionListener(object : RecognitionListener {
                    override fun onReadyForSpeech(params: Bundle?) {}
                    override fun onBeginningOfSpeech() {}
                    override fun onRmsChanged(rmsdB: Float) {}
                    override fun onBufferReceived(buffer: ByteArray?) {}
                    override fun onEndOfSpeech() {}
                    override fun onError(error: Int) {}
                    override fun onEvent(eventType: Int, params: Bundle?) {}

                    override fun onPartialResults(partialResults: Bundle?) {
                        val matches = partialResults
                            ?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                        val top = matches?.firstOrNull()?.trim().orEmpty()
                        if (top.isNotEmpty()) {
                            onPartialTranscript(top)
                        }
                    }

                    override fun onResults(results: Bundle?) {
                        val matches = results
                            ?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                        val top = matches?.firstOrNull()?.trim().orEmpty()
                        if (top.isNotEmpty()) {
                            onFinalTranscript(top)
                        }
                    }
                })

                val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
                    putExtra(
                        RecognizerIntent.EXTRA_LANGUAGE_MODEL,
                        RecognizerIntent.LANGUAGE_MODEL_FREE_FORM
                    )
                    putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true)
                    if (languageBcp47 != "auto" && languageBcp47.isNotBlank()) {
                        putExtra(RecognizerIntent.EXTRA_LANGUAGE, languageBcp47)
                        putExtra(RecognizerIntent.EXTRA_LANGUAGE_PREFERENCE, languageBcp47)
                    }
                }
                sr.startListening(intent)
                speechRecognizer = sr
            } catch (_: Throwable) {
                speechRecognizer = null
            }
        }
    }

    private fun buildSymmetricBars(normLevel: Float): FloatArray {
        val half = halfBars.size
        for (i in half - 1 downTo 1) {
            halfBars[i] = (halfBars[i - 1] * 0.86f).coerceIn(0.10f, 1.0f)
        }
        val peak = (0.14f + normLevel * 0.86f).coerceIn(0.12f, 1.0f)
        halfBars[0] = (halfBars[0] * 0.35f) + (peak * 0.65f)

        val out = FloatArray(BAR_COUNT)
        for (i in 0 until half) {
            val env = cos((i.toDouble() / half) * (Math.PI * 0.44))
                .toFloat()
                .coerceIn(0.22f, 1.0f)
            val h = min(1.0f, max(0.10f, halfBars[i] * env))
            out[half - 1 - i] = h
            out[half + i] = h
        }
        return out
    }
}
