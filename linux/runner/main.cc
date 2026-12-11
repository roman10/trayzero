#include <stdio.h>
#include <unistd.h>

#include "assistant_host.h"
#include "my_application.h"

int main(int argc, char** argv) {
  assistant_host_prepare(&argc, argv);
  g_autoptr(MyApplication) app = my_application_new();
  const int status = g_application_run(G_APPLICATION(app), argc, argv);

  // Leave without running library destructors. Quitting stops the main loop
  // but leaves the Flutter engine running: its raster thread can still be
  // drawing with Mesa, and exit() would unload Mesa under it (a SIGSEGV on
  // quit, most often right after a start). Destroying the window first is no
  // better, as the view frees what the raster thread draws into. Before it
  // agreed to quit, Flutter closed the database and the AI assistant socket
  // (TrayzeroBinding.beforeExit), and shutdown has run, so nothing is left.
  fflush(nullptr);
  _exit(status);
}
