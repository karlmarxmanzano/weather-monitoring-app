package com.example.weather_monitoring_tool

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class WeatherMonitoringWidgetProvider : AppWidgetProvider() {

  override fun onUpdate(
    context: Context,
    appWidgetManager: AppWidgetManager,
    appWidgetIds: IntArray
  ) {
    // for (appWidgetId in appWidgetIds) {
    //   // val views = RemoteViews(context.packageName, R.layout.weather_widget)

    //   // val prefs = HomeWidgetPlugin.getData(context)
      
    //   // val rawTemp = (prefs.all["temp"] as? Number)?.toDouble() ?: 0.0
      
    //   // val rawTemp = prefs.getLong("temp", 0L)
    //   // val rawHum = prefs.getLong("humidity", -1L)

    //   // val temp: Double = if (rawTemp > 0) rawTemp / 10.0 else Double.NaN
    //   // val hum = if (rawHum >= 0) rawHum.toDouble() else Double.NaN
  
    //   // val condition = prefs.getString("condition", "--") ?: "--"
    //   // val online = prefs.getBoolean("deviceOnline", false)
    //   // val updatedAt = prefs.getLong("updatedAt", 0L)
      
    //   // val tempText = if (rawTemp == 0.0) {
    //   //     "--"
    //   // } else {
    //   //     "%.1f°C".format(rawTemp)
    //   // }
      
    //   // views.setTextViewText(
    //   //   R.id.tvTemp,
    //   //   tempText
    //   // )

    //   // views.setTextViewText(
    //   //   R.id.tvHumidity,
    //   //   if (rawHum.isNaN()) "Humidity: -- %"
    //   //   else String.format(Locale.getDefault(), "Humidity: %.0f %%", hum)
    //   // )
      
    //   // views.setTextViewText(R.id.tvCondition, "Condition ASD: $condition")
    //   // views.setTextViewText(R.id.tvDevice, "Device: " + if (online) "Online" else "Offline")

    //   // val formatted = if (updatedAt <= 0) "--"
    //   // else SimpleDateFormat("MMM d, HH:mm", Locale.getDefault()).format(Date(updatedAt))
    //   // views.setTextViewText(R.id.tvUpdated, "Updated: $formatted")

    //   // appWidgetManager.updateAppWidget(appWidgetId, views)
    // }
  }
}