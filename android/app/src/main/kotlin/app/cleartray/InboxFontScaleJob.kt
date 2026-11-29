package app.cleartray

import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.provider.Settings

/**
 * The launcher scales TextViews itself, but the provider must remeasure the
 * compact header to decide whether Process belongs in the footer. A system
 * content trigger survives process death without keeping Trayzero running.
 */
class InboxFontScaleJob : JobService() {
    override fun onStartJob(params: JobParameters): Boolean {
        val provider = ComponentName(this, InboxListWidgetProvider::class.java)
        if (AppWidgetManager.getInstance(this).getAppWidgetIds(provider).isNotEmpty()) {
            InboxListWidgetProvider.refreshAll(this)
            // A content trigger is one-shot. Replacing the running job transfers
            // changes observed during this refresh to the next invocation.
            schedule(this)
        }
        return false
    }

    override fun onStopJob(params: JobParameters) = true

    companion object {
        private const val JOB_ID = 0x545A01

        fun watch(context: Context) {
            val scheduler = context.getSystemService(JobScheduler::class.java)
            if (scheduler.getPendingJob(JOB_ID) == null) schedule(context)
        }

        fun cancel(context: Context) {
            context.getSystemService(JobScheduler::class.java).cancel(JOB_ID)
        }

        private fun schedule(context: Context) {
            val fontScale = Settings.System.getUriFor(Settings.System.FONT_SCALE)
            val job = JobInfo.Builder(JOB_ID, ComponentName(context, InboxFontScaleJob::class.java))
                .addTriggerContentUri(JobInfo.TriggerContentUri(fontScale, 0))
                .setTriggerContentUpdateDelay(1)
                .setTriggerContentMaxDelay(1)
                .build()
            context.getSystemService(JobScheduler::class.java).schedule(job)
        }
    }
}
