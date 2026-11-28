package dev.swiftcrossui.androidbackend

import android.R
import android.app.Activity
import android.content.Context
import android.content.res.ColorStateList
import android.graphics.Color
import android.graphics.drawable.ColorDrawable
import android.graphics.drawable.Drawable
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.RippleDrawable
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.view.accessibility.AccessibilityNodeInfo
import android.widget.FrameLayout

class CustomButton(activity: Activity) : FrameLayout(activity) {
    var buttonStyle: Short = ButtonStyle.BORDERED
    var action: SwiftAction? = null
    private var alignLeading = false

    private val density = resources.displayMetrics.density

    companion object {
        const val horizontalPadding = 20
        const val verticalPadding = 10
        const val formRowHorizontalPadding = 16
        const val formRowVerticalPadding = 12

        const val borderedButtonStyle = ButtonStyle.BORDERED
        const val plainButtonStyle = ButtonStyle.PLAIN
        const val borderlessButtonStyle = ButtonStyle.BORDERLESS

        private val BORDERED_ATTR = R.attr.selectableItemBackground
        private val BORDERLESS_ATTR = R.attr.selectableItemBackgroundBorderless

        private fun getDrawable(context: Context, attrId: Int): Drawable? {
            val outValue = TypedValue()
            context.theme.resolveAttribute(attrId, outValue, true)
            return context.getDrawable(outValue.resourceId)
        }
    }

    object ButtonStyle {
        const val BORDERED: Short = 0
        const val PLAIN: Short = 1
        const val BORDERLESS: Short = 2
    }

    init {
        isClickable = true
        isFocusable = true

        setOnClickListener { _ -> if (isEnabled) this.action?.call() }
    }

    fun set(
        action: SwiftAction,
        buttonStyle: Short,
        isEnabled: Boolean,
        isDarkMode: Boolean,
        alignLeading: Boolean,
    ) {
        this.buttonStyle = buttonStyle
        this.action = action
        this.isEnabled = isEnabled
        this.alignLeading = alignLeading

        updateChildGravity()
        updateButtonStyle(isDarkMode)
    }

    private fun updateChildGravity() {
        val gravity =
            if (alignLeading) Gravity.START or Gravity.CENTER_VERTICAL
            else Gravity.CENTER
        for (i in 0 until childCount) {
            val child = getChildAt(i)
            val lp = child.layoutParams as? LayoutParams ?: continue
            if (lp.gravity != gravity) {
                lp.gravity = gravity
                child.layoutParams = lp
            }
        }
    }

    fun updateButtonStyle(isDarkMode: Boolean) {
        // Why 38% opacity was chosen:
        // https://m2.material.io/design/interaction/states.html#disabled
        alpha = if (isEnabled) 1.0f else 0.38f

        val convertedHorizontalPadding = (horizontalPadding * density).toInt()
        val convertedVerticalPadding = (verticalPadding * density).toInt()

        when (buttonStyle) {
            ButtonStyle.BORDERED -> {
                val pillShape =
                    GradientDrawable().apply {
                        shape = GradientDrawable.RECTANGLE
                        setColor(MaterialExpressive.primaryContainer(context, isDarkMode))
                        cornerRadius = 999f * density
                    }
                background =
                    if (isEnabled) {
                        RippleDrawable(
                            ColorStateList.valueOf(
                                MaterialExpressive.rippleColor(context, isDarkMode)
                            ),
                            pillShape,
                            pillShape,
                        )
                    } else {
                        pillShape
                    }
                foreground = null
                setPadding(
                    convertedHorizontalPadding,
                    convertedVerticalPadding,
                    convertedHorizontalPadding,
                    convertedVerticalPadding,
                )
            }
            ButtonStyle.PLAIN,
            ButtonStyle.BORDERLESS -> {
                background = null
                if (alignLeading) {
                    val rowH = (formRowHorizontalPadding * density).toInt()
                    val rowV = (formRowVerticalPadding * density).toInt()
                    setPadding(rowH, rowV, rowH, rowV)
                    foreground =
                        if (isEnabled) {
                            RippleDrawable(
                                ColorStateList.valueOf(
                                    MaterialExpressive.rippleColor(context, isDarkMode)
                                ),
                                null,
                                ColorDrawable(Color.WHITE),
                            )
                        } else {
                            null
                        }
                } else {
                    setPadding(0, 0, 0, 0)
                    foreground = if (isEnabled) getDrawable(context, BORDERLESS_ATTR) else null
                }
            }
            else -> {
                background = null
                foreground = if (isEnabled) getDrawable(context, BORDERED_ATTR) else null
                setPadding(
                    convertedHorizontalPadding,
                    convertedVerticalPadding,
                    convertedHorizontalPadding,
                    convertedVerticalPadding,
                )
            }
        }
    }

    override fun onInitializeAccessibilityNodeInfo(info: AccessibilityNodeInfo) {
        super.onInitializeAccessibilityNodeInfo(info)
        info.className = "android.widget.Button"
    }

    override fun addView(child: View, index: Int, params: ViewGroup.LayoutParams) {
        val frameParams = params as? LayoutParams ?: LayoutParams(params)

        frameParams.gravity =
            if (alignLeading) Gravity.START or Gravity.CENTER_VERTICAL
            else Gravity.CENTER
        frameParams.width = ViewGroup.LayoutParams.WRAP_CONTENT
        frameParams.height = ViewGroup.LayoutParams.WRAP_CONTENT

        super.addView(child, index, frameParams)
    }
}
