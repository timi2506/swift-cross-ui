package dev.swiftcrossui.androidbackend

import android.app.AlertDialog
import android.app.Dialog
import android.content.res.ColorStateList
import android.content.res.Configuration
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.ColorDrawable
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.RippleDrawable
import android.os.Bundle
import android.util.TypedValue
import android.view.Gravity
import android.view.ViewGroup
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import androidx.appcompat.app.AppCompatDialogFragment

class AlertFragment() : AppCompatDialogFragment() {
    private var titleView: TextView? = null
    private var titleText: String? = null

    private var buttonContainer: LinearLayout? = null
    private var buttonTexts: Array<String>? = null

    var buttonIndex = -1
        private set

    var action: SwiftAction? = null

    private fun isDarkMode(): Boolean {
        val ctx = context ?: return false
        val nightMode = ctx.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK
        return nightMode == Configuration.UI_MODE_NIGHT_YES
    }

    private fun dp(value: Float): Int {
        return TypedValue.applyDimension(
                TypedValue.COMPLEX_UNIT_DIP,
                value,
                resources.displayMetrics,
            )
            .toInt()
    }

    override fun onCreateDialog(savedInstanceState: Bundle?): Dialog {
        val ctx = requireContext()
        val dark = isDarkMode()

        val rootView = LinearLayout(ctx)
        rootView.orientation = LinearLayout.VERTICAL
        rootView.setPadding(dp(24f), dp(24f), dp(24f), dp(20f))

        val dialogBackground =
            GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                cornerRadius = dp(28f).toFloat()
                setColor(MaterialExpressive.surfaceContainerHigh(ctx, dark))
            }
        rootView.background = dialogBackground
        rootView.clipToOutline = true

        val titleView = TextView(ctx)
        titleView.setTextSize(TypedValue.COMPLEX_UNIT_SP, 22f)
        titleView.typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
        titleView.setTextColor(MaterialExpressive.onSurface(ctx, dark))

        val titleLayoutParams =
            LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT,
                0.0f,
            )
        titleLayoutParams.setMargins(0, 0, 0, dp(20f))

        titleView.layoutParams = titleLayoutParams
        titleView.gravity = Gravity.START or Gravity.TOP
        titleText?.let { titleView.setText(it) }

        this.titleView = titleView
        rootView.addView(titleView)

        val buttonContainer = LinearLayout(ctx)
        buttonContainer.gravity = Gravity.END

        this.buttonContainer = buttonContainer
        setButtons()
        rootView.addView(buttonContainer)

        val dialog = AlertDialog.Builder(activity).setView(rootView).create()
        dialog.window?.setBackgroundDrawable(ColorDrawable(Color.TRANSPARENT))

        dialog.setCanceledOnTouchOutside(false)
        this.setCancelable(false)

        return dialog
    }

    override fun onDestroyView() {
        titleView = null
        buttonContainer = null
        super.onDestroyView()
    }

    fun update(title: String, buttons: Array<String>) {
        titleText = title
        titleView?.setText(title)

        buttonTexts = buttons
        setButtons()
    }

    private fun setButtons() {
        val buttonTexts = buttonTexts ?: return
        val buttonContainer = buttonContainer ?: return
        val ctx = context ?: return
        val dark = isDarkMode()

        buttonContainer.removeAllViews()

        val vertical = buttonTexts.size > 3
        buttonContainer.orientation = if (vertical) LinearLayout.VERTICAL else LinearLayout.HORIZONTAL

        val primaryColor = MaterialExpressive.primary(ctx, dark)
        val onPrimaryColor = MaterialExpressive.onPrimary(ctx, dark)
        val rippleColor = MaterialExpressive.rippleColor(ctx, dark)

        for ((i, text) in buttonTexts.withIndex()) {
            val isPrimaryAction = i == buttonTexts.lastIndex
            val button = Button(ctx)
            button.setText(text)
            button.isAllCaps = false
            button.setTextSize(TypedValue.COMPLEX_UNIT_SP, 14f)
            button.typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
            button.minHeight = 0
            button.minimumHeight = 0
            button.minWidth = 0
            button.minimumWidth = 0
            button.stateListAnimator = null
            button.setPadding(dp(18f), dp(10f), dp(18f), dp(10f))

            val pillMask =
                GradientDrawable().apply {
                    shape = GradientDrawable.RECTANGLE
                    cornerRadius = dp(999f).toFloat()
                    setColor(Color.WHITE)
                }

            if (isPrimaryAction) {
                val filledPill =
                    GradientDrawable().apply {
                        shape = GradientDrawable.RECTANGLE
                        cornerRadius = dp(999f).toFloat()
                        setColor(primaryColor)
                    }
                button.background =
                    RippleDrawable(ColorStateList.valueOf(rippleColor), filledPill, pillMask)
                button.setTextColor(onPrimaryColor)
            } else {
                button.background =
                    RippleDrawable(ColorStateList.valueOf(rippleColor), null, pillMask)
                button.setTextColor(primaryColor)
            }

            val lp =
                LinearLayout.LayoutParams(
                    if (vertical) ViewGroup.LayoutParams.MATCH_PARENT
                    else ViewGroup.LayoutParams.WRAP_CONTENT,
                    ViewGroup.LayoutParams.WRAP_CONTENT,
                )
            if (vertical && i > 0) {
                lp.topMargin = dp(8f)
            } else if (!vertical && i > 0) {
                lp.marginStart = dp(8f)
            }
            button.layoutParams = lp

            button.setOnClickListener { _ ->
                buttonIndex = i
                dismiss()
                action?.call()
            }

            buttonContainer.addView(button)
        }
    }
}
