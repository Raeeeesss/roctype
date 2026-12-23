package com.roc.type.ime

import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.inputmethodservice.InputMethodService
import android.os.Build
import android.text.TextUtils
import android.util.TypedValue
import android.view.Gravity
import android.view.KeyEvent
import android.view.View
import android.view.ViewGroup
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InputMethodManager
import android.widget.FrameLayout
import android.widget.HorizontalScrollView
import android.widget.LinearLayout
import android.widget.TextView
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import com.roc.type.MainActivity
import com.roc.type.bridge.ImeBridgeRepository

/**
 * Native Warm-Editorial Android System Keyboard (`com.roc.type.ime.RocTypeImeService`).
 *
 * Implements Part 1.4 Screen 3 & Part 5.1 of `spec.md`:
 * - Warm paper `#FAF8F5` surface, top AI Tone & `Fix Text` bar, 60fps symmetric grey
 *   waveform + terracotta aura, matte-black `#141413` primary pill, refined `#FFFFFF`
 *   on `#F2EEE8` QWERTY mode, mandatory Globe IME switcher, and strict `PasswordFieldGuard`.
 */
class RocTypeImeService : InputMethodService() {

    private lateinit var audioCapture: ImeAudioCapture

    private var rootContainer: LinearLayout? = null
    private var topAiBar: LinearLayout? = null
    private var voiceStudioContainer: LinearLayout? = null
    private var qwertyContainer: LinearLayout? = null
    private var waveformView: ImeWaveformView? = null
    private var previewRibbonText: TextView? = null
    private var primaryActionLabel: TextView? = null
    private var modeToggleChip: TextView? = null

    private val toneChipViews = mutableMapOf<String, TextView>()

    private var activeTone: String = "EXECUTIVE"
    private var activeVoiceLang: String = "en-IN"
    private var activeLangLabel: String = "EN"
    private var showNumberRow: Boolean = true
    private var hapticEnabled: Boolean = true
    private var keyHeightDp: Float = 45f
    private var isVoiceMode: Boolean = false
    private var isRecording: Boolean = false
    private var isShiftUppercase: Boolean = false
    private var isSymbolsLayer: Boolean = false
    private var activeHostPackage: String? = null
    private var currentEditorInfo: EditorInfo? = null
    private var latestRawTranscript: String = ""

    // Warm Editorial Design Tokens
    private val colorPaperCanvas = Color.rgb(0xFA, 0xF8, 0xF5)
    private val colorQwertyTray = Color.rgb(0xF2, 0xEE, 0xE8)
    private val colorSurfacePure = Color.WHITE
    private val colorSurfaceSubtle = Color.rgb(0xF4, 0xF0, 0xEA)
    private val colorTerracotta = Color.rgb(0xD9, 0x77, 0x57)
    private val colorInkPrimary = Color.rgb(0x1A, 0x19, 0x18)
    private val colorInkSecondary = Color.rgb(0x6E, 0x6A, 0x65)
    private val colorInkMuted = Color.rgb(0x9E, 0x98, 0x91)
    private val colorMatteBlack = Color.rgb(0x14, 0x14, 0x13)
    private val colorHairlineBorder = Color.rgb(0xEC, 0xE7, 0xE1)

    override fun onCreate() {
        super.onCreate()
        audioCapture = ImeAudioCapture(this)
    }

    override fun onCreateInputView(): View {
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(colorPaperCanvas)
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        }

        // API 35 / 36 mandatory edge-to-edge bottom navigation bar inset handling
        ViewCompat.setOnApplyWindowInsetsListener(root) { view, insets ->
            val navBars = insets.getInsets(WindowInsetsCompat.Type.navigationBars())
            view.setPadding(0, 0, 0, navBars.bottom)
            insets
        }

        // Top hairline divider
        root.addView(View(this).apply {
            setBackgroundColor(colorHairlineBorder)
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                dpInt(1f)
            )
        })

        val aiBar = buildTopAiBar()
        val voicePane = buildVoiceStudioPane()
        val qwertyPane = buildWarmQwertyPane()

        root.addView(aiBar)
        root.addView(voicePane)
        root.addView(qwertyPane)

        rootContainer = root
        topAiBar = aiBar
        voiceStudioContainer = voicePane
        qwertyContainer = qwertyPane

        applyLayoutForGuard(PasswordFieldGuard.inspect(currentEditorInfo))
        return root
    }

    override fun onStartInputView(info: EditorInfo?, restarting: Boolean) {
        super.onStartInputView(info, restarting)
        currentEditorInfo = info
        activeHostPackage = info?.packageName

        // Reload synced keyboard customization preferences from MainActivity
        val sp = getSharedPreferences(MainActivity.PREFS_NAME, Context.MODE_PRIVATE)
        activeVoiceLang = sp.getString("voiceLanguage", "auto") ?: "auto"
        activeLangLabel = sp.getString("languageShortLabel", "Auto") ?: "Auto"
        showNumberRow = sp.getBoolean("showNumberRow", true)
        hapticEnabled = sp.getBoolean("hapticKeyClick", true)
        keyHeightDp = when (sp.getString("keyboardHeightCode", "STANDARD")) {
            "COMPACT" -> 40f
            "TALL" -> 52f
            else -> 45f
        }
        isVoiceMode = false
        qwertyContainer?.let { rebuildQwertyRows(it) }

        val guard = PasswordFieldGuard.inspect(info)
        applyLayoutForGuard(guard)
    }

    override fun onFinishInputView(finishingInput: Boolean) {
        stopRecordingImmediately()
        super.onFinishInputView(finishingInput)
    }

    override fun onWindowHidden() {
        stopRecordingImmediately()
        super.onWindowHidden()
    }

    override fun onDestroy() {
        stopRecordingImmediately()
        super.onDestroy()
    }

    private fun applyLayoutForGuard(guard: PasswordFieldGuard.GuardStatus) {
        if (guard.isPasswordOrPin) {
            stopRecordingImmediately()
            isVoiceMode = false
            topAiBar?.visibility = View.GONE
            voiceStudioContainer?.visibility = View.GONE
            qwertyContainer?.visibility = View.VISIBLE
            previewRibbonText?.text = ""
        } else {
            topAiBar?.visibility = View.VISIBLE
            updateVoiceVsQwertyVisibility()
        }
    }

    private fun updateVoiceVsQwertyVisibility() {
        if (isVoiceMode) {
            voiceStudioContainer?.visibility = View.VISIBLE
            qwertyContainer?.visibility = View.GONE
            modeToggleChip?.text = "✕ Keys"
        } else {
            stopRecordingImmediately()
            voiceStudioContainer?.visibility = View.GONE
            qwertyContainer?.visibility = View.VISIBLE
            modeToggleChip?.text = "● Speak"
        }
    }

    // -------------------------------------------------------------------------
    // Top AI Bar (42dp): Spark Emblem | Tone Chips | Fix Text | QWERTY/Voice | Globe
    // -------------------------------------------------------------------------
    private fun buildTopAiBar(): LinearLayout {
        val bar = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dpInt(10f), dpInt(6f), dpInt(10f), dpInt(6f))
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                dpInt(44f)
            )
        }

        // Left ROC spark dot emblem
        val sparkBadge = TextView(this).apply {
            text = "✦"
            setTextColor(colorTerracotta)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 16f)
            setPadding(dpInt(4f), 0, dpInt(8f), 0)
        }
        bar.addView(sparkBadge)

        // Scrollable center tone chips + Fix Text pill
        val scroll = HorizontalScrollView(this).apply {
            isHorizontalScrollBarEnabled = false
            layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f)
        }
        val chipRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }

        // Cycle Voice Language Chip (Auto / EN / മലയാളം / हिन्दी / தமிழ் / عربي)
        val langChoices = listOf(
            "auto" to "Auto",
            "en-IN" to "EN",
            "ml-IN" to "മലയാളം",
            "hi-IN" to "हिन्दी",
            "ta-IN" to "தமிழ்",
            "ar-SA" to "عربي",
        )
        lateinit var langChip: TextView
        langChip = createPillChip("🌐 $activeLangLabel", isHighlighted = false) {
            val curIdx = langChoices.indexOfFirst { it.first == activeVoiceLang }.coerceAtLeast(0)
            val next = langChoices[(curIdx + 1) % langChoices.size]
            activeVoiceLang = next.first
            activeLangLabel = next.second
            langChip.text = "🌐 $activeLangLabel"
            getSharedPreferences(MainActivity.PREFS_NAME, Context.MODE_PRIVATE)
                .edit()
                .putString("voiceLanguage", activeVoiceLang)
                .putString("languageShortLabel", activeLangLabel)
                .apply()
        }
        chipRow.addView(langChip)

        val fixChip = createPillChip("✦ Fix", isHighlighted = false, isAccentOutline = true) {
            fixExistingTextInHostField()
        }
        chipRow.addView(fixChip)
        scroll.addView(chipRow)
        bar.addView(scroll)

        // Prominent Speak / Keys Toggle
        val toggle = createPillChip("● Speak", isHighlighted = true) {
            isVoiceMode = !isVoiceMode
            updateVoiceVsQwertyVisibility()
            if (isVoiceMode && !isRecording) {
                onVoicePrimaryPillTapped()
            }
        }
        modeToggleChip = toggle
        bar.addView(toggle)

        // Mandatory Next-Input-Method Globe Switcher
        val globe = TextView(this).apply {
            text = "🌐"
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 15f)
            gravity = Gravity.CENTER
            setPadding(dpInt(8f), dpInt(4f), dpInt(6f), dpInt(4f))
            setOnClickListener { switchToNextKeyboardSafely() }
        }
        bar.addView(globe)

        return bar
    }

    private fun refreshToneChips() {
        for ((code, view) in toneChipViews) {
            val selected = code == activeTone
            view.background = roundedRect(
                fillColor = if (selected) colorMatteBlack else colorSurfaceSubtle,
                strokeColor = if (selected) colorMatteBlack else colorHairlineBorder,
                radiusDp = 999f
            )
            view.setTextColor(if (selected) Color.WHITE else colorInkPrimary)
        }
    }

    // -------------------------------------------------------------------------
    // Voice Studio Canvas (Warm Paper + Preview Ribbon + Waveform + Finish Pill)
    // -------------------------------------------------------------------------
    private fun buildVoiceStudioPane(): LinearLayout {
        val pane = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            setBackgroundColor(colorPaperCanvas)
            setPadding(dpInt(14f), dpInt(6f), dpInt(14f), dpInt(10f))
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                dpInt(228f)
            )
        }

        // Live single-line editorial serif preview ribbon
        val preview = TextView(this).apply {
            text = "Speak freely in broken English or Manglish…"
            setTextColor(colorInkSecondary)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 14.5f)
            typeface = Typeface.SERIF
            maxLines = 2
            ellipsize = TextUtils.TruncateAt.END
            gravity = Gravity.CENTER
            setPadding(dpInt(12f), dpInt(4f), dpInt(12f), dpInt(4f))
        }
        previewRibbonText = preview
        pane.addView(preview)

        // Floating Pure-White Rounded Dock inside IME
        val dock = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            background = roundedRect(
                fillColor = colorSurfacePure,
                strokeColor = colorHairlineBorder,
                radiusDp = 24f
            )
            setPadding(dpInt(12f), dpInt(10f), dpInt(12f), dpInt(10f))
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                0,
                1f
            )
        }

        val wave = ImeWaveformView(this).apply {
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                0,
                1f
            )
        }
        waveformView = wave
        dock.addView(wave)

        // Centered Matte-Black Action Pill (`Tap to Speak` / `Finish`)
        val pill = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER
            background = roundedRect(
                fillColor = colorMatteBlack,
                strokeColor = colorMatteBlack,
                radiusDp = 999f
            )
            setPadding(dpInt(20f), dpInt(9f), dpInt(20f), dpInt(9f))
            setOnClickListener { onVoicePrimaryPillTapped() }
        }

        val dot = View(this).apply {
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(colorTerracotta)
            }
            layoutParams = LinearLayout.LayoutParams(dpInt(9f), dpInt(9f)).apply {
                rightMargin = dpInt(8f)
            }
        }
        val label = TextView(this).apply {
            text = "Tap to Speak"
            setTextColor(Color.WHITE)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 14f)
            typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
        }
        primaryActionLabel = label
        pill.addView(dot)
        pill.addView(label)
        dock.addView(pill)

        // Tiny editorial footer
        val footer = TextView(this).apply {
            text = "Language: Auto → Perfect English"
            setTextColor(colorInkMuted)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 11.5f)
            setPadding(0, dpInt(6f), 0, 0)
        }
        dock.addView(footer)

        pane.addView(dock)
        return pane
    }

    private fun onVoicePrimaryPillTapped() {
        val guard = PasswordFieldGuard.inspect(currentEditorInfo)
        if (guard.isPasswordOrPin) return

        if (!isRecording) {
            latestRawTranscript = ""
            val started = audioCapture.startCapture(
                languageBcp47 = activeVoiceLang,
                onWaveformFrame = { bars, level ->
                    waveformView?.updateWaveform(bars, level)
                },
                onPartialTranscript = { partial ->
                    latestRawTranscript = partial
                    previewRibbonText?.text = partial
                    currentInputConnection?.setComposingText(partial, 1)
                },
                onFinalTranscript = { finalSpoken ->
                    latestRawTranscript = finalSpoken
                    finishAndCommitPolishedSpeech()
                },
                onPermissionMissing = {
                    previewRibbonText?.text =
                        "Tap here to grant Microphone access in RocType."
                    previewRibbonText?.setOnClickListener {
                        openHostPermissionOnboarding()
                    }
                }
            )
            if (started) {
                isRecording = true
                primaryActionLabel?.text = "Finish"
                previewRibbonText?.text = "Listening… speak naturally"
                previewRibbonText?.setOnClickListener(null)
            }
        } else {
            finishAndCommitPolishedSpeech()
        }
    }

    private fun finishAndCommitPolishedSpeech() {
        val capturedRaw = latestRawTranscript.trim()
        stopRecordingImmediately()

        if (capturedRaw.isEmpty()) {
            previewRibbonText?.text = "Speak freely in broken English or Manglish…"
            return
        }

        previewRibbonText?.text = "Polishing to Perfect English…"
        val info = currentEditorInfo
        ImeBridgeRepository.polishUtterance(
            rawText = capturedRaw,
            tone = activeTone,
            hostPackage = activeHostPackage,
            androidInputType = info?.inputType ?: 0,
            androidImeOptions = info?.imeOptions ?: 0,
        ) { polished ->
            val ic = currentInputConnection
            if (ic != null && polished.isNotEmpty()) {
                ic.beginBatchEdit()
                ic.finishComposingText()
                ic.commitText("$polished ", 1)
                ic.endBatchEdit()
                previewRibbonText?.text = polished
            }
        }
    }

    /**
     * 1-Tap "Fix Selected / Previous Text" Mode:
     * Reads rough text already typed inside WhatsApp/Gmail and replaces it
     * atomically inside `beginBatchEdit()` / `endBatchEdit()`.
     */
    private fun fixExistingTextInHostField() {
        val guard = PasswordFieldGuard.inspect(currentEditorInfo)
        if (guard.isPasswordOrPin) return

        val ic = currentInputConnection ?: return
        val selected = ic.getSelectedText(0)?.toString().orEmpty()
        val usingSelection = selected.isNotBlank()
        val targetText = if (usingSelection) {
            selected
        } else {
            ic.getTextBeforeCursor(600, 0)?.toString().orEmpty()
        }

        if (targetText.isBlank()) {
            previewRibbonText?.text = "Type or select rough English first, then tap Fix Text."
            return
        }

        previewRibbonText?.text = "Polishing existing text…"
        val info = currentEditorInfo
        ImeBridgeRepository.polishUtterance(
            rawText = targetText,
            tone = activeTone,
            hostPackage = activeHostPackage,
            androidInputType = info?.inputType ?: 0,
            androidImeOptions = info?.imeOptions ?: 0,
        ) { polished ->
            val conn = currentInputConnection ?: return@polishUtterance
            if (polished.isEmpty()) return@polishUtterance
            conn.beginBatchEdit()
            if (usingSelection) {
                conn.commitText(polished, 1)
            } else {
                conn.deleteSurroundingText(targetText.length, 0)
                conn.commitText(polished, 1)
            }
            conn.endBatchEdit()
            previewRibbonText?.text = polished
        }
    }

    private fun stopRecordingImmediately() {
        isRecording = false
        audioCapture.stopAndRelease()
        waveformView?.resetIdle()
        primaryActionLabel?.text = "Tap to Speak"
    }

    private fun openHostPermissionOnboarding() {
        try {
            val intent = Intent(this, MainActivity::class.java).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
                putExtra("open_speech_setup", true)
            }
            startActivity(intent)
        } catch (_: Throwable) {
        }
    }

    // -------------------------------------------------------------------------
    // Clean Warm-Alabaster QWERTY Mode (Passwords, Numbers & Manual Edits)
    // -------------------------------------------------------------------------
    private fun buildWarmQwertyPane(): LinearLayout {
        val tray = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(colorQwertyTray)
            setPadding(dpInt(4f), dpInt(8f), dpInt(4f), dpInt(10f))
            visibility = View.GONE
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        }
        rebuildQwertyRows(tray)
        return tray
    }

    private fun rebuildQwertyRows(tray: LinearLayout) {
        tray.removeAllViews()
        val baseRows = if (isSymbolsLayer) {
            listOf(
                listOf("1", "2", "3", "4", "5", "6", "7", "8", "9", "0"),
                listOf("@", "#", "₹", "$", "%", "&", "-", "+", "(", ")"),
                listOf("ABC", "*", "\"", "'", ":", ";", "!", "?", "⌫"),
            )
        } else {
            buildList {
                if (showNumberRow) {
                    add(listOf("1", "2", "3", "4", "5", "6", "7", "8", "9", "0"))
                }
                add(listOf("q", "w", "e", "r", "t", "y", "u", "i", "o", "p"))
                add(listOf("a", "s", "d", "f", "g", "h", "j", "k", "l"))
                add(listOf("⇧", "z", "x", "c", "v", "b", "n", "m", "⌫"))
            }
        }

        for (rowKeys in baseRows) {
            val row = LinearLayout(this).apply {
                orientation = LinearLayout.HORIZONTAL
                gravity = Gravity.CENTER
                layoutParams = LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT,
                    dpInt(keyHeightDp)
                ).apply { bottomMargin = dpInt(5f) }
            }
            for (rawKey in rowKeys) {
                val display = if (!isSymbolsLayer && rawKey.length == 1 && isShiftUppercase) {
                    rawKey.uppercase()
                } else {
                    rawKey
                }
                val weight = if (rawKey.length > 1 || rawKey == "⇧" || rawKey == "⌫") 1.4f else 1f
                row.addView(createQwertyKeycap(display, weight) {
                    handleQwertyKeyTap(rawKey, tray)
                })
            }
            tray.addView(row)
        }

        // Bottom spacebar row (123 | Globe | Space | . | Done)
        val bottomRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                dpInt(46f)
            )
        }
        bottomRow.addView(createQwertyKeycap(if (isSymbolsLayer) "ABC" else "123", 1.3f, subtle = true) {
            isSymbolsLayer = !isSymbolsLayer
            rebuildQwertyRows(tray)
        })
        bottomRow.addView(createQwertyKeycap("🌐", 1.1f, subtle = true) {
            switchToNextKeyboardSafely()
        })
        bottomRow.addView(createQwertyKeycap("RocType", 4.4f) {
            currentInputConnection?.commitText(" ", 1)
        })
        bottomRow.addView(createQwertyKeycap(".", 1.0f, subtle = true) {
            currentInputConnection?.commitText(".", 1)
        })
        bottomRow.addView(createQwertyKeycap("↵", 1.5f, mattePrimary = true) {
            sendEnterOrEditorAction()
        })
        tray.addView(bottomRow)
    }

    private fun handleQwertyKeyTap(rawKey: String, tray: LinearLayout) {
        val ic = currentInputConnection ?: return
        when (rawKey) {
            "⇧" -> {
                isShiftUppercase = !isShiftUppercase
                rebuildQwertyRows(tray)
            }
            "ABC" -> {
                isSymbolsLayer = false
                rebuildQwertyRows(tray)
            }
            "⌫" -> {
                val selected = ic.getSelectedText(0)
                if (!selected.isNullOrEmpty()) {
                    ic.commitText("", 1)
                } else {
                    ic.deleteSurroundingText(1, 0)
                }
            }
            else -> {
                val out = if (!isSymbolsLayer && isShiftUppercase) rawKey.uppercase() else rawKey
                ic.commitText(out, 1)
                if (isShiftUppercase) {
                    isShiftUppercase = false
                    rebuildQwertyRows(tray)
                }
            }
        }
    }

    private fun sendEnterOrEditorAction() {
        val ic = currentInputConnection ?: return
        val info = currentEditorInfo
        val action = (info?.imeOptions ?: 0) and EditorInfo.IME_MASK_ACTION
        if (action != EditorInfo.IME_ACTION_NONE && action != EditorInfo.IME_ACTION_UNSPECIFIED) {
            ic.performEditorAction(action)
        } else {
            ic.sendKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_ENTER))
            ic.sendKeyEvent(KeyEvent(KeyEvent.ACTION_UP, KeyEvent.KEYCODE_ENTER))
        }
    }

    private fun switchToNextKeyboardSafely() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            val switched = switchToNextInputMethod(false)
            if (switched) return
        }
        val imm = getSystemService(Context.INPUT_METHOD_SERVICE) as? InputMethodManager
        imm?.showInputMethodPicker()
    }

    private fun createPillChip(
        label: String,
        isHighlighted: Boolean,
        isAccentOutline: Boolean = false,
        onClick: () -> Unit,
    ): TextView {
        return TextView(this).apply {
            text = label
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 12.5f)
            typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
            setTextColor(
                when {
                    isHighlighted -> Color.WHITE
                    isAccentOutline -> colorTerracotta
                    else -> colorInkPrimary
                }
            )
            background = roundedRect(
                fillColor = if (isHighlighted) colorMatteBlack else colorSurfaceSubtle,
                strokeColor = when {
                    isHighlighted -> colorMatteBlack
                    isAccentOutline -> colorTerracotta
                    else -> colorHairlineBorder
                },
                radiusDp = 999f
            )
            setPadding(dpInt(11f), dpInt(5f), dpInt(11f), dpInt(5f))
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            ).apply { rightMargin = dpInt(6f) }
            setOnClickListener {
                if (hapticEnabled) {
                    isHapticFeedbackEnabled = true
                    performHapticFeedback(android.view.HapticFeedbackConstants.KEYBOARD_TAP)
                }
                onClick()
            }
        }
    }

    private fun createQwertyKeycap(
        label: String,
        weight: Float,
        subtle: Boolean = false,
        mattePrimary: Boolean = false,
        onClick: () -> Unit,
    ): FrameLayout {
        val wrapper = FrameLayout(this).apply {
            layoutParams = LinearLayout.LayoutParams(
                0,
                ViewGroup.LayoutParams.MATCH_PARENT,
                weight
            ).apply {
                leftMargin = dpInt(2.5f)
                rightMargin = dpInt(2.5f)
            }
        }
        val key = TextView(this).apply {
            text = label
            gravity = Gravity.CENTER
            setTextSize(TypedValue.COMPLEX_UNIT_SP, if (label.length > 3) 13f else 16f)
            setTextColor(if (mattePrimary) Color.WHITE else colorInkPrimary)
            background = roundedRect(
                fillColor = when {
                    mattePrimary -> colorMatteBlack
                    subtle -> colorSurfaceSubtle
                    else -> colorSurfacePure
                },
                strokeColor = if (mattePrimary) colorMatteBlack else colorHairlineBorder,
                radiusDp = 8f
            )
            setOnClickListener {
                if (hapticEnabled) {
                    isHapticFeedbackEnabled = true
                    performHapticFeedback(android.view.HapticFeedbackConstants.KEYBOARD_TAP)
                }
                onClick()
            }
        }
        wrapper.addView(
            key,
            FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT
            )
        )
        return wrapper
    }

    private fun roundedRect(fillColor: Int, strokeColor: Int, radiusDp: Float): GradientDrawable {
        return GradientDrawable().apply {
            shape = GradientDrawable.RECTANGLE
            cornerRadius = dp(radiusDp)
            setColor(fillColor)
            setStroke(maxOf(1, dpInt(0.8f)), strokeColor)
        }
    }

    private fun dp(v: Float): Float = v * resources.displayMetrics.density
    private fun dpInt(v: Float): Int = (v * resources.displayMetrics.density).toInt()
}
