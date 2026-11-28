package dev.swiftcrossui.androidbackend

import android.app.Activity
import android.content.res.ColorStateList
import com.google.android.material.materialswitch.MaterialSwitch

class CustomSwitch(activity: Activity) : MaterialSwitch(activity) {
    fun applyMaterialStyle(isDarkMode: Boolean) {
        val states =
            arrayOf(
                intArrayOf(android.R.attr.state_checked),
                intArrayOf(-android.R.attr.state_checked),
            )

        trackTintList =
            ColorStateList(
                states,
                intArrayOf(
                    MaterialExpressive.primary(context, isDarkMode),
                    MaterialExpressive.surfaceContainerHigh(context, isDarkMode),
                ),
            )

        thumbTintList =
            ColorStateList(
                states,
                intArrayOf(
                    MaterialExpressive.onPrimary(context, isDarkMode),
                    MaterialExpressive.outline(context, isDarkMode),
                ),
            )

        trackDecorationTintList =
            ColorStateList(
                states,
                intArrayOf(
                    MaterialExpressive.primary(context, isDarkMode),
                    MaterialExpressive.outline(context, isDarkMode),
                ),
            )
    }
}
