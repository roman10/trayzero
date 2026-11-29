package app.cleartray

import android.app.Activity
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.util.Log
import android.view.inputmethod.EditorInfo
import android.widget.Button
import android.widget.EditText
import android.widget.Toast
import androidx.core.widget.doAfterTextChanged

/** A transient, text-only composer over the launcher. The main app drains its queue. */
class WidgetCaptureActivity : Activity() {
    companion object {
        fun pendingIntent(context: Context): PendingIntent = PendingIntent.getActivity(
            context, 0, Intent(context, WidgetCaptureActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.widget_capture_dialog)
        setFinishOnTouchOutside(false)

        val text = findViewById<EditText>(R.id.widget_capture_text)
        val add = findViewById<Button>(R.id.widget_capture_add)
        text.doAfterTextChanged {
            add.isEnabled = !it.isNullOrBlank()
        }
        add.isEnabled = text.text.isNotBlank()
        text.setImeActionLabel(add.text, EditorInfo.IME_ACTION_DONE)
        text.setOnEditorActionListener { _, action, event ->
            if (action == EditorInfo.IME_ACTION_DONE && event == null) {
                if (add.isEnabled) add.performClick()
                true
            } else {
                false
            }
        }
        text.requestFocus()

        findViewById<Button>(R.id.widget_capture_cancel).setOnClickListener { finish() }
        add.setOnClickListener {
            val draft = text.text.toString().trim()
            if (draft.isEmpty() || isFinishing) return@setOnClickListener
            try {
                ExternalQueue.appendCapture(applicationContext, draft)
            } catch (error: Exception) {
                Log.e("TrayzeroWidget", "Could not save the capture", error)
                text.error = getString(R.string.widget_capture_error)
                return@setOnClickListener
            }
            CleartrayInboxWidgetProvider.refresh(applicationContext)
            LaunchLinks.notifyQueueChanged()
            Toast.makeText(applicationContext, R.string.widget_capture_saved, Toast.LENGTH_SHORT).show()
            finish()
        }
    }
}
