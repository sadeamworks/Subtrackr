package com.example.subtrackr

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class SubTrackrWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.subtrackr_widget).apply {
                // Monthly total
                val monthlyTotal = widgetData.getString("monthly_total", "\$0.00")
                setTextViewText(R.id.monthly_total, monthlyTotal)

                // Next renewal
                val nextName = widgetData.getString("next_name", "")
                val nextCost = widgetData.getString("next_cost", "")
                val nextDays = widgetData.getString("next_days", "")

                setTextViewText(R.id.next_name, nextName)
                setTextViewText(R.id.next_cost, nextCost)

                if (nextDays != null && nextDays.isNotEmpty()) {
                    val days = nextDays.toIntOrNull() ?: 0
                    val daysText = when {
                        days == 0 -> "Today"
                        days == 1 -> "Tomorrow"
                        days > 0 -> "In $days days"
                        else -> "${-days}d ago"
                    }
                    setTextViewText(R.id.next_days, daysText)
                } else {
                    setTextViewText(R.id.next_days, "")
                }
            }

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
