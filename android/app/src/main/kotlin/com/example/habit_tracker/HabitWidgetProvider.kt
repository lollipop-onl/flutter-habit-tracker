package com.example.habit_tracker

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin
import org.json.JSONArray

class HabitWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.habit_widget)

            val widgetData = HomeWidgetPlugin.getData(context)
            val habitsJson = widgetData.getString("hw_habits_json", "[]")
            val todayLabel = widgetData.getString("hw_today_label", "0 / 0 完了")
            val completionRateStr = widgetData.getString("hw_completion_rate", "0.0")
            val completionRate = completionRateStr?.toFloatOrNull() ?: 0.0f

            val habitTextIds = intArrayOf(
                R.id.habit_1, R.id.habit_2, R.id.habit_3, R.id.habit_4, R.id.habit_5
            )

            try {
                val habits = JSONArray(habitsJson)
                for (i in habitTextIds.indices) {
                    if (i < habits.length()) {
                        val habit = habits.getJSONObject(i)
                        val emoji = habit.getString("emoji")
                        val name = habit.getString("name")
                        val done = habit.getBoolean("done")
                        val check = if (done) "✅" else "⬜"
                        views.setTextViewText(habitTextIds[i], "$check $emoji $name")
                        views.setViewVisibility(habitTextIds[i], View.VISIBLE)
                    } else {
                        views.setViewVisibility(habitTextIds[i], View.GONE)
                    }
                }
            } catch (e: Exception) {
                for (id in habitTextIds) {
                    views.setViewVisibility(id, View.GONE)
                }
            }

            views.setProgressBar(R.id.progress_bar, 100, (completionRate * 100).toInt(), false)
            views.setTextViewText(R.id.today_label, todayLabel)

            // Tap to open app
            val intent = Intent(context, MainActivity::class.java)
            val pendingIntent = PendingIntent.getActivity(
                context, 0, intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_title, pendingIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
