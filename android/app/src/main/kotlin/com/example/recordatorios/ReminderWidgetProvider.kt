package com.example.recordatorios

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray

/**
 * Widget de pantalla de inicio que muestra los recordatorios de hoy.
 * Los datos los escribe la app Flutter mediante el paquete home_widget.
 */
class ReminderWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.reminder_widget)

            val title = widgetData.getString("widget_title", "Recordatorios de hoy")
                ?: "Recordatorios de hoy"
            val count = widgetData.getInt("widget_count", 0)
            val itemsJson = widgetData.getString("widget_items", "[]") ?: "[]"
            val bg = widgetData.getInt("widget_bg", 0xFFF2F2F7.toInt())
            val fg = widgetData.getInt("widget_fg", 0xFF1C1C1E.toInt())

            views.setTextViewText(R.id.widget_title, title)
            views.setTextViewText(R.id.widget_count, count.toString())

            val builder = StringBuilder()
            val arr = JSONArray(itemsJson)
            if (arr.length() == 0) {
                builder.append("Sin recordatorios para hoy")
            } else {
                for (i in 0 until arr.length()) {
                    builder.append("•  ").append(arr.getString(i))
                    if (i < arr.length() - 1) builder.append("\n")
                }
            }
            views.setTextViewText(R.id.widget_items, builder.toString())

            views.setInt(R.id.widget_root, "setBackgroundColor", bg)
            views.setTextColor(R.id.widget_title, fg)
            views.setTextColor(R.id.widget_items, fg)
            views.setTextColor(R.id.widget_count, fg)

            val intent = Intent(context, MainActivity::class.java)
            val pendingIntent = PendingIntent.getActivity(
                context,
                0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
