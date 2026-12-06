package com.example.keepinventory

import android.app.Activity
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.provider.Settings
import android.view.HapticFeedbackConstants
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Vibración al tocar (CORE-023). En móviles con motor háptico avanzado
 * (Android 11+ y primitivas compatibles) cada acción tiene su propio tacto;
 * si no, se usa la vibración táctil estándar del sistema. Si el usuario quitó
 * la vibración táctil en Android, no vibra.
 */
class HapticsChannel(private val activity: Activity, messenger: BinaryMessenger) {
    private val vibrator: Vibrator? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            (activity.getSystemService(VibratorManager::class.java))?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            activity.getSystemService(Vibrator::class.java)
        }

    init {
        MethodChannel(messenger, "com.example.keepinventory/haptics").setMethodCallHandler { call, result ->
            if (call.method == "play") {
                play(call.argument<String>("name") ?: "tap")
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
    }

    private fun systemHapticsOn(): Boolean =
        Settings.System.getInt(activity.contentResolver, Settings.System.HAPTIC_FEEDBACK_ENABLED, 1) != 0

    private fun play(name: String) {
        if (!systemHapticsOn()) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R && playComposition(name)) return
        // Respaldo: vibración táctil estándar
        val constant = when (name) {
            "limit", "delete" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) HapticFeedbackConstants.REJECT else HapticFeedbackConstants.LONG_PRESS
            "error" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) HapticFeedbackConstants.REJECT else HapticFeedbackConstants.LONG_PRESS
            "success", "save" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) HapticFeedbackConstants.CONFIRM else HapticFeedbackConstants.VIRTUAL_KEY
            "select", "toggle" -> HapticFeedbackConstants.CLOCK_TICK
            else -> HapticFeedbackConstants.KEYBOARD_TAP
        }
        activity.window?.decorView?.performHapticFeedback(constant)
    }

    @androidx.annotation.RequiresApi(Build.VERSION_CODES.R)
    private fun playComposition(name: String): Boolean {
        val v = vibrator ?: return false
        val parts: List<Pair<Int, Float>> = when (name) {
            "limit" -> listOf(VibrationEffect.Composition.PRIMITIVE_THUD to 0.8f)
            "success" -> listOf(
                VibrationEffect.Composition.PRIMITIVE_QUICK_RISE to 0.6f,
                VibrationEffect.Composition.PRIMITIVE_CLICK to 1f,
            )
            "select" -> listOf(VibrationEffect.Composition.PRIMITIVE_LOW_TICK to 0.7f)
            "toggle" -> listOf(VibrationEffect.Composition.PRIMITIVE_TICK to 0.9f)
            "save" -> listOf(VibrationEffect.Composition.PRIMITIVE_CLICK to 0.7f)
            "delete" -> listOf(
                VibrationEffect.Composition.PRIMITIVE_QUICK_FALL to 0.7f,
                VibrationEffect.Composition.PRIMITIVE_THUD to 0.5f,
            )
            "error" -> listOf(
                VibrationEffect.Composition.PRIMITIVE_THUD to 0.9f,
                VibrationEffect.Composition.PRIMITIVE_THUD to 0.9f,
            )
            else -> listOf(VibrationEffect.Composition.PRIMITIVE_TICK to 0.6f)
        }
        if (!v.areAllPrimitivesSupported(*parts.map { it.first }.toIntArray())) return false
        val composition = VibrationEffect.startComposition()
        for ((primitive, scale) in parts) composition.addPrimitive(primitive, scale)
        v.vibrate(composition.compose())
        return true
    }
}
