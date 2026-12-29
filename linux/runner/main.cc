#include <limits.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

#include <string>

#include "app_contract.h"
#include "app_identity.h"
#include "assistant_host.h"
#include "linux_paths.h"
#include "my_application.h"

// `trayzero add …`, `trayzero --help`: the command beside the app (ADR 0028)
// takes over. The app itself has no arguments but the helper's, so a typo is
// answered in the terminal instead of opening a window.
static bool is_command(int argc, char** argv) {
  return argc > 1 && strcmp(argv[1], TRAYZERO_BACKGROUND_FLAG) != 0;
}

static int run_command(char** argv) {
  char self[PATH_MAX];
  const ssize_t size = readlink("/proc/self/exe", self, sizeof(self));
  if (size > 0) {
    const std::string app(self, static_cast<size_t>(size));
    const std::string command = app.substr(0, app.rfind('/')) + "/trayzero-cli";
    execv(command.c_str(), argv);
  }
  fprintf(stderr, "trayzero: the command line tool is missing. Reinstall "
                  "Trayzero, then try again.\n");
  return 1;
}

int main(int argc, char** argv) {
  if (is_command(argc, argv)) return run_command(argv);
#ifndef TRAYZERO_IDENTITY_PRODUCTION
  // Without its own folder, path_provider_linux would open the everyday app's
  // old one, named after the executable.
  if (!MakePrivateDirs(TrayzeroDataDir())) {
    fprintf(stderr, "%s: cannot make its data folder.\n", TRAYZERO_APP_NAME);
    return 1;
  }
#endif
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
