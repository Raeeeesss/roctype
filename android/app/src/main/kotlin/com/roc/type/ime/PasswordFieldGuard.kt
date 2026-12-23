package com.roc.type.ime

import android.text.InputType
import android.view.inputmethod.EditorInfo

/**
 * Strict Android InputType Password / PIN / Sensitive Input Shield (API 34–37).
 * Guarantees zero voice capture, zero preview candidates, and zero ROC Memory
 * persistence whenever password or no-personalized-learning bitmasks are set.
 */
object PasswordFieldGuard {

    data class GuardStatus(
        val isPasswordOrPin: Boolean,
        val allowPersonalizedMemory: Boolean,
    )

    fun inspect(info: EditorInfo?): GuardStatus {
        if (info == null) {
            return GuardStatus(isPasswordOrPin = false, allowPersonalizedMemory = true)
        }

        val inputType = info.inputType
        if (inputType == InputType.TYPE_NULL) {
            return GuardStatus(isPasswordOrPin = false, allowPersonalizedMemory = false)
        }

        val inputClass = inputType and InputType.TYPE_MASK_CLASS
        val variation = inputType and InputType.TYPE_MASK_VARIATION

        val isTextPassword = inputClass == InputType.TYPE_CLASS_TEXT && (
            variation == InputType.TYPE_TEXT_VARIATION_PASSWORD ||
                variation == InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD ||
                variation == InputType.TYPE_TEXT_VARIATION_WEB_PASSWORD
            )

        val isNumberPassword = inputClass == InputType.TYPE_CLASS_NUMBER &&
            variation == InputType.TYPE_NUMBER_VARIATION_PASSWORD

        val isPassword = isTextPassword || isNumberPassword
        val noLearningFlag =
            (info.imeOptions and EditorInfo.IME_FLAG_NO_PERSONALIZED_LEARNING) != 0

        return GuardStatus(
            isPasswordOrPin = isPassword,
            allowPersonalizedMemory = !isPassword && !noLearningFlag,
        )
    }
}
