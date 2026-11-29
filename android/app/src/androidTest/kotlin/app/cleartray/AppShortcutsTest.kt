package app.cleartray

import android.content.Context
import androidx.test.platform.app.InstrumentationRegistry
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** The *Today* launcher shortcut follows the opt-in Today setting (ADR 0007). */
class AppShortcutsTest {
    private val prefs = InstrumentationRegistry.getInstrumentation().targetContext
        .getSharedPreferences("test_app_shortcuts", Context.MODE_PRIVATE)

    @Test
    fun todayIsListedOnlyWhileTurnedOn() {
        prefs.edit().clear().commit()
        assertFalse("fresh install: Today is off by default", AppShortcuts.todayEnabled(prefs))

        prefs.edit().putString(ExternalQueue.SNAPSHOT_KEY, """{"day":"2026-11-28","items":[],"off":true}""").commit()
        assertFalse(AppShortcuts.todayEnabled(prefs))

        prefs.edit().putString(ExternalQueue.SNAPSHOT_KEY, """{"day":"2026-11-28","items":[]}""").commit()
        assertFalse("an older snapshot does not establish opt-in", AppShortcuts.todayEnabled(prefs))

        prefs.edit().putString(ExternalQueue.SNAPSHOT_KEY, """{"day":"2026-11-28","items":[],"off":"false"}""").commit()
        assertFalse(AppShortcuts.todayEnabled(prefs))

        prefs.edit().putString(ExternalQueue.SNAPSHOT_KEY, """{"day":"2026-11-28","items":[],"off":false}""").commit()
        assertTrue(AppShortcuts.todayEnabled(prefs))

        prefs.edit().putString(ExternalQueue.SNAPSHOT_KEY, "not json").commit()
        assertFalse(AppShortcuts.todayEnabled(prefs))
    }
}
