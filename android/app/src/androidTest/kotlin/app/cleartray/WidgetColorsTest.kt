package app.cleartray

import android.content.ContextWrapper
import android.content.res.Configuration
import android.graphics.Color
import android.os.Build
import android.util.SizeF
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.TextView
import androidx.test.platform.app.InstrumentationRegistry
import es.antonborri.home_widget.HomeWidgetPlugin
import org.junit.Assert.assertEquals
import org.junit.Test

class WidgetColorsTest {
    @Test
    fun transparentWidgetsKeepForegroundOpaqueAndResetOnReapply() {
        val runner = InstrumentationRegistry.getInstrumentation()
        val context = object : ContextWrapper(runner.targetContext) {
            override fun getSharedPreferences(name: String, mode: Int) =
                baseContext.getSharedPreferences("colors_test_$name", mode)
        }
        val prefs = HomeWidgetPlugin.getData(context)
        val count = CleartrayInboxWidgetProvider()
        fun widgets() = listOf(
            TodayWidgetProvider.viewsAtHeight(
                context, TodayWidgetProvider.Snapshot(listOf(TodayWidgetProvider.Row("a", "Task")), 0, 0),
                210f, clockWidth = 320f,
            ) to R.id.today_row_title,
            InboxListWidgetProvider.views(
                context, listOf(InboxListWidgetProvider.Row("b", "Task")), 1, SizeF(320f, 210f), null, true, true,
            ) to R.id.inbox_row_title,
            count.views(context, 1, true, clockWidth = 320f) to R.id.widget_count,
        )
        runner.runOnMainSync {
            val parent = FrameLayout(context)
            try {
                prefs.edit().putString("widget_colors", """{"foreground":"light","opacity":0}""").commit()
                val roots = widgets().map { (views, title) ->
                    views.apply(context, parent).also { root ->
                        assertEquals(0, root.findViewById<ImageView>(R.id.widget_surface).imageAlpha)
                        assertEquals(Color.WHITE, root.findViewById<TextView>(title).currentTextColor)
                        assertEquals(Color.WHITE, root.findViewById<TextView>(R.id.widget_clock).currentTextColor)
                    }
                }
                for (tone in listOf("light", "dark")) {
                    val settings = """{"background":"$tone","foreground":"$tone","opacity":75}"""
                    prefs.edit().putString("widget_colors", settings).commit()
                    widgets().forEachIndexed { index, (views, title) ->
                        val root = roots[index]
                        views.reapply(context, root)
                        val actual = root.findViewById<TextView>(title).currentTextColor
                        assertEquals(tone == "light", Color.luminance(actual) < 0.5f)
                        assertEquals(actual, root.findViewById<TextView>(R.id.widget_clock).currentTextColor)
                    }
                }
                prefs.edit().remove("widget_colors").commit()
                widgets().forEachIndexed { index, (views, title) ->
                    val root = roots[index]
                    views.reapply(context, root)
                    assertEquals(255, root.findViewById<ImageView>(R.id.widget_surface).imageAlpha)
                    val expected = if (title == R.id.widget_count) Color.WHITE else context.getColor(R.color.today_widget_text)
                    assertEquals(expected, root.findViewById<TextView>(title).currentTextColor)
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && title != R.id.widget_count) {
                        // The launcher can inflate an already published widget in either theme.
                        for (mode in listOf(Configuration.UI_MODE_NIGHT_NO, Configuration.UI_MODE_NIGHT_YES)) {
                            val config = Configuration(context.resources.configuration)
                            config.uiMode = (config.uiMode and Configuration.UI_MODE_NIGHT_MASK.inv()) or mode
                            val host = context.createConfigurationContext(config)
                            val themed = views.apply(host, FrameLayout(host))
                            assertEquals(host.getColor(R.color.today_widget_text),
                                themed.findViewById<TextView>(title).currentTextColor)
                        }
                    }
                }
            } finally {
                prefs.edit().remove("widget_colors").commit()
            }
        }
    }
}
