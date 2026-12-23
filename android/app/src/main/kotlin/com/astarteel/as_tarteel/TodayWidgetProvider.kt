package com.astarteel.as_tarteel

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Color
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/** Home screen widget: today's hifz and review progress, and the five prayers to tick. */
class TodayWidgetProvider : HomeWidgetProvider() {

  private val prayers = listOf(
    "fajr" to R.id.prayer_fajr,
    "dhuhr" to R.id.prayer_dhuhr,
    "asr" to R.id.prayer_asr,
    "maghrib" to R.id.prayer_maghrib,
    "isha" to R.id.prayer_isha,
  )

  override fun onUpdate(
    context: Context,
    appWidgetManager: AppWidgetManager,
    appWidgetIds: IntArray,
    widgetData: SharedPreferences,
  ) {
    val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
    val fresh = widgetData.getString("date", null) == today
    appWidgetIds.forEach { widgetId ->
      val views = RemoteViews(context.packageName, R.layout.today_widget).apply {
        setOnClickPendingIntent(R.id.widget_root, HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java))
        setTextViewText(R.id.widget_title, widgetData.getString("title", null) ?: "As Tarteel")
        val tasks = if (fresh) widgetData.getString("tasks", null) else widgetData.getString("stale", null)
        setTextViewText(R.id.widget_tasks, tasks ?: "")
        setTextViewText(R.id.widget_worship, if (fresh) widgetData.getString("worship", null) ?: "" else "")
        prayers.forEach { (id, viewId) ->
          val done = fresh && widgetData.getBoolean("done_$id", false)
          val label = widgetData.getString("label_$id", null) ?: id
          setTextViewText(viewId, if (done) "✓ $label" else label)
          setInt(viewId, "setBackgroundResource", if (done) R.drawable.widget_prayer_done else R.drawable.widget_prayer)
          setTextColor(viewId, if (done) Color.parseColor("#1A1405") else Color.parseColor("#0F1B40"))
          setOnClickPendingIntent(
            viewId,
            HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("astarteel://tick?id=$id")),
          )
        }
      }
      appWidgetManager.updateAppWidget(widgetId, views)
    }
  }
}
