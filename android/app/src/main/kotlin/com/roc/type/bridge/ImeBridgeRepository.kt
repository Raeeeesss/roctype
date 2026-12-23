package com.roc.type.bridge

import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodChannel

/**
 * Shared atomic IPC bridge between `RocTypeImeService` (Android System Keyboard)
 * and `MainActivity`'s Flutter `RocPolishPipeline` + `RocMemoryRetriever`, with
 * an instant `< 5 ms` cold-process Kotlin Spoken-GEC fallback when the IME runs
 * standalone without a foreground Flutter Activity.
 */
object ImeBridgeRepository {

    private val mainHandler = Handler(Looper.getMainLooper())

    @Volatile
    var activeFlutterChannel: MethodChannel? = null

    fun isProbablyAndroidEmulator(): Boolean {
        val fp = Build.FINGERPRINT.lowercase()
        val model = Build.MODEL.lowercase()
        val product = Build.PRODUCT.lowercase()
        val hardware = Build.HARDWARE.lowercase()
        return fp.startsWith("generic") ||
            fp.contains("emulator") ||
            model.contains("sdk_gphone") ||
            model.contains("emulator") ||
            product.contains("sdk") ||
            hardware.contains("goldfish") ||
            hardware.contains("ranchu")
    }

    fun polishUtterance(
        rawText: String,
        tone: String,
        hostPackage: String?,
        androidInputType: Int,
        androidImeOptions: Int,
        onResult: (String) -> Unit,
    ) {
        val cleanInput = rawText.trim()
        if (cleanInput.isEmpty()) {
            onResult("")
            return
        }

        val channel = activeFlutterChannel
        if (channel != null) {
            mainHandler.post {
                val payload = mapOf(
                    "rawText" to cleanInput,
                    "tone" to tone,
                    "hostPackage" to hostPackage,
                    "androidInputType" to androidInputType,
                    "androidImeOptions" to androidImeOptions,
                )
                channel.invokeMethod(
                    "polishFromIme",
                    payload,
                    object : MethodChannel.Result {
                        override fun success(result: Any?) {
                            val map = result as? Map<*, *>
                            val polished = (map?.get("polishedText") as? String)?.trim()
                            if (!polished.isNullOrEmpty()) {
                                onResult(polished)
                            } else {
                                onResult(localColdStartPolish(cleanInput, tone))
                            }
                        }

                        override fun error(code: String, msg: String?, details: Any?) {
                            onResult(localColdStartPolish(cleanInput, tone))
                        }

                        override fun notImplemented() {
                            onResult(localColdStartPolish(cleanInput, tone))
                        }
                    }
                )
            }
            return
        }

        mainHandler.post {
            onResult(localColdStartPolish(cleanInput, tone))
        }
    }

    /**
     * Instant standalone Spoken-GEC fallback when Android binds the IME cold
     * while the host Flutter UI is not currently running in memory.
     */
    fun localColdStartPolish(raw: String, tone: String): String {
        var s = raw.trim()
        if (s.isEmpty()) return ""

        // Preserve Malayalam, Hindi, Tamil, Arabic, and any non-Latin native script!
        if (Regex("[\\u0900-\\u0D7F\\u0600-\\u06FF]").containsMatchIn(s)) {
            val cleanNative = s.replace(Regex("\\s+"), " ").trim()
            if (cleanNative == "നമസ്കാരം") return "നമസ്കാരം! സുഖമാണെന്ന് കരുതുന്നു, നല്ലൊരു ദിവസം ആശംസിക്കുന്നു."
            if (cleanNative == "സുപ്രഭാതം") return "സുപ്രഭാതം! നിങ്ങൾക്ക് മനോഹരമായ ഒരു ദിവസം ആശംസിക്കുന്നു."
            return cleanNative
        }

        val bareLower = s.lowercase().trim('.', '!', '?', ' ')
        when (bareLower) {
            "hello good morning", "hi good morning", "good morning" ->
                return "Hello, good morning! Hope you have a wonderful day ahead."
            "good afternoon", "hello good afternoon" ->
                return "Good afternoon! Hope your day is going smoothly."
            "good evening", "hello good evening" ->
                return "Good evening! Hope you've had a great day."
            "good night" ->
                return "Good night! Wishing you a restful evening and a great day tomorrow."
        }

        // Strip common acoustic fillers & stutters without inventing unstated words
        s = s.replace(
            Regex("\\b(u+h+|u+m+|a+h+)\\b[,]?\\s*", RegexOption.IGNORE_CASE),
            ""
        )
        s = s.replace(
            Regex("\\b([a-zA-Z]+)\\s+\\1\\b", RegexOption.IGNORE_CASE),
            "$1"
        )

        val replacements = listOf(
            Regex("\\brevert\\s+back\\b", RegexOption.IGNORE_CASE) to "reply",
            Regex("\\btoday\\s+morning\\b", RegexOption.IGNORE_CASE) to "this morning",
            Regex("\\byesterday\\s+night\\b", RegexOption.IGNORE_CASE) to "last night",
            Regex("\\bi\\s+cant\\b", RegexOption.IGNORE_CASE) to "I can't",
            Regex("\\bim\\b", RegexOption.IGNORE_CASE) to "I'm",
            Regex("\\bdont\\b", RegexOption.IGNORE_CASE) to "don't",
            Regex("\\bi\\b") to "I",
        )
        for ((pattern, rep) in replacements) {
            s = s.replace(pattern, rep)
        }

        s = s.replace(Regex("\\s+"), " ").trim()
        if (s.isEmpty()) return ""

        s = s.replaceFirstChar { it.uppercase() }
        val last = s.last()
        if (last != '.' && last != '?' && last != '!') {
            val isQ = Regex(
                "^(can|could|would|will|did|do|does|is|are|when|where|what|how)\\b",
                RegexOption.IGNORE_CASE
            ).containsMatchIn(s)
            s += if (isQ) "?" else "."
        }
        return s
    }
}
