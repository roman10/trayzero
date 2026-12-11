#ifndef RUNNER_TRAY_ITEM_H_
#define RUNNER_TRAY_ITEM_H_

#include <gio/gio.h>

// The tray item of a Trayzero that runs without a window (ADR 0023 §2).
//
// It uses the system's AppIndicator library if there is one, loaded when
// needed, so the app neither links to it nor ships it. A desktop without a
// tray (plain GNOME) gets a quiet notification with the same actions while an
// assistant is connected. Opening Trayzero from the app menu works either way.

void tray_item_init(GApplication* application,
                    void (*open)(),
                    void (*quit)());

// Shows or updates the item. [in_use] says an assistant is connected.
void tray_item_show(const char* title,
                    const char* open_label,
                    const char* quit_label,
                    gboolean in_use);

// Does nothing without a shown item.
void tray_item_hide();

#endif  // RUNNER_TRAY_ITEM_H_
