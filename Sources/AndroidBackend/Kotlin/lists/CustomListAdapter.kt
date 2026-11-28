package dev.swiftcrossui.androidbackend.lists

import android.graphics.Color
import android.graphics.drawable.ColorDrawable
import android.graphics.drawable.GradientDrawable
import android.view.View
import android.view.ViewGroup
import android.widget.AbsListView
import android.widget.BaseAdapter
import android.widget.ListView
import dev.swiftcrossui.androidbackend.MaterialExpressive

// All the existing concrete adapters require an XML resource ID.
class CustomListAdapter : BaseAdapter() {
    private var views = arrayOf<View>()
    private var heights = intArrayOf()

    var isEnabled = true
    private var isGrouped = false
    private var isDarkMode = false

    fun setViews(newViews: Array<View>, newHeights: IntArray) {
        require(newViews.size == newHeights.size)
        views = newViews
        heights = newHeights
        notifyDataSetChanged()
    }

    fun configureListView(listView: ListView, isGrouped: Boolean, isDarkMode: Boolean) {
        val styleChanged = this.isGrouped != isGrouped || this.isDarkMode != isDarkMode
        this.isGrouped = isGrouped
        this.isDarkMode = isDarkMode

        val density = listView.resources.displayMetrics.density
        if (isGrouped) {
            listView.choiceMode = AbsListView.CHOICE_MODE_NONE
            listView.selector = ColorDrawable(Color.TRANSPARENT)
            listView.divider = ColorDrawable(Color.TRANSPARENT)
            listView.dividerHeight = (2f * density).toInt()
        } else {
            listView.choiceMode = AbsListView.CHOICE_MODE_SINGLE
            listView.selector = ColorDrawable(0x32a1a1a1)
        }

        if (styleChanged && views.isNotEmpty()) {
            notifyDataSetChanged()
        }
    }

    override fun areAllItemsEnabled() = isEnabled

    override fun isEnabled(position: Int) = isEnabled

    override fun getCount() = views.size

    override fun getItem(position: Int) = views[position]

    override fun getItemId(position: Int) = position.toLong()

    override fun getView(position: Int, convertView: View?, parent: ViewGroup): View {
        val view = views[position]

        val height = heights[position] - (parent as ListView).dividerHeight

        view.layoutParams =
            if (convertView === view) {
                // Reuse the existing layoutParams when applicable in case it's a subclass of
                // ViewGroup.LayoutParams
                val lp = convertView.layoutParams
                lp.height = height
                lp.width = parent.width
                lp
            } else {
                ViewGroup.LayoutParams(parent.width, height)
            }

        if (isGrouped) {
            val density = parent.resources.displayMetrics.density
            val largeRadius = 24f * density
            val smallRadius = 4f * density
            val topRadius = if (position == 0) largeRadius else smallRadius
            val bottomRadius = if (position == views.lastIndex) largeRadius else smallRadius

            val cardBackground =
                GradientDrawable().apply {
                    shape = GradientDrawable.RECTANGLE
                    cornerRadii =
                        floatArrayOf(
                            topRadius,
                            topRadius,
                            topRadius,
                            topRadius,
                            bottomRadius,
                            bottomRadius,
                            bottomRadius,
                            bottomRadius,
                        )
                    setColor(MaterialExpressive.surfaceContainer(parent.context, isDarkMode))
                }
            view.background = cardBackground
            view.clipToOutline = true
        } else {
            view.background = null
            view.clipToOutline = false
        }

        return view
    }
}
