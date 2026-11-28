package dev.swiftcrossui.androidbackend

import android.content.Context
import android.graphics.Color
import android.os.Build

/**
 * Material 3 / Material You Expressive dynamic color tokens.
 *
 * Uses the system's wallpaper-derived Material You palette on Android 12+ (API 31+)
 * and falls back to the Material 3 baseline tonal palette on earlier versions.
 */
object MaterialExpressive {
    fun surfaceBackground(context: Context, isDarkMode: Boolean): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            context.getColor(
                if (isDarkMode) android.R.color.system_neutral1_900
                else android.R.color.system_neutral1_10
            )
        } else {
            if (isDarkMode) Color.parseColor("#141218") else Color.parseColor("#FEF7FF")
        }
    }

    fun surfaceContainer(context: Context, isDarkMode: Boolean): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            context.getColor(
                if (isDarkMode) android.R.color.system_neutral1_800
                else android.R.color.system_neutral1_50
            )
        } else {
            if (isDarkMode) Color.parseColor("#211F26") else Color.parseColor("#F3EDF7")
        }
    }

    fun surfaceContainerHigh(context: Context, isDarkMode: Boolean): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            context.getColor(
                if (isDarkMode) android.R.color.system_neutral1_700
                else android.R.color.system_neutral1_100
            )
        } else {
            if (isDarkMode) Color.parseColor("#2B2930") else Color.parseColor("#ECE6F0")
        }
    }

    fun primary(context: Context, isDarkMode: Boolean): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            context.getColor(
                if (isDarkMode) android.R.color.system_accent1_200
                else android.R.color.system_accent1_600
            )
        } else {
            if (isDarkMode) Color.parseColor("#D0BCFF") else Color.parseColor("#6750A4")
        }
    }

    fun onPrimary(context: Context, isDarkMode: Boolean): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            context.getColor(
                if (isDarkMode) android.R.color.system_accent1_800
                else android.R.color.system_neutral1_0
            )
        } else {
            if (isDarkMode) Color.parseColor("#381E72") else Color.WHITE
        }
    }

    fun primaryContainer(context: Context, isDarkMode: Boolean): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            context.getColor(
                if (isDarkMode) android.R.color.system_accent1_700
                else android.R.color.system_accent1_100
            )
        } else {
            if (isDarkMode) Color.parseColor("#4F378B") else Color.parseColor("#EADDFF")
        }
    }

    fun outline(context: Context, isDarkMode: Boolean): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            context.getColor(
                if (isDarkMode) android.R.color.system_neutral2_400
                else android.R.color.system_neutral2_500
            )
        } else {
            if (isDarkMode) Color.parseColor("#938F99") else Color.parseColor("#79747E")
        }
    }

    fun onSurface(context: Context, isDarkMode: Boolean): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            context.getColor(
                if (isDarkMode) android.R.color.system_neutral1_100
                else android.R.color.system_neutral1_900
            )
        } else {
            if (isDarkMode) Color.parseColor("#E6E0E9") else Color.parseColor("#1D1B20")
        }
    }

    fun rippleColor(context: Context, isDarkMode: Boolean): Int {
        val base = primary(context, isDarkMode)
        return Color.argb(40, Color.red(base), Color.green(base), Color.blue(base))
    }
}
