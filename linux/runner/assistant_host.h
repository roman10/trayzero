#ifndef RUNNER_ASSISTANT_HOST_H_
#define RUNNER_ASSISTANT_HOST_H_

#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>

// Native side of AI assistants on Linux (ADR 0023 §2): the on/off switch, the
// socket folder, the background start requested by trayzero-mcp, its tray
// item, and the lock that keeps two copies from opening the same data.

// Call first in main(), before GTK starts. Takes the helper's argument out of
// [argv]. A background start that must not go on (assistants are off, or
// another copy is running) ends the process here with a TrayzeroExitCode.
void assistant_host_prepare(int* argc, char** argv);

// A background start that finds a running copy on the session bus ends here:
// it must not ask that copy for a window.
void assistant_host_leave_if_background();

// Whether this copy may open the data. FALSE if another copy has it open;
// that copy has then been asked to show its window. GApplication already
// finds a running copy on the same session bus; this covers a copy on another
// bus or none, and one that is still quitting.
gboolean assistant_host_claim_data();

// Connects the method channel `app.trayzero/assistant`. Call once [window]
// is realized, before anything shows it.
void assistant_host_attach(GApplication* application,
                           GtkWindow* window,
                           FlView* view);

// TRUE while the app runs for assistants only, without a window.
gboolean assistant_host_in_background();

// Brings the window forward, also after a background start.
void assistant_host_show_window();

// Takes the tray item away. Call when the application shuts down.
void assistant_host_shutdown();

#endif  // RUNNER_ASSISTANT_HOST_H_
