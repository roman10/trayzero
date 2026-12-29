// `trayzero` on macOS (ADR 0028): Trayzero.app/Contents/Helpers/trayzero.
// Alone it opens the app; given arguments it becomes the command beside it.
//
// The command is Dart, which has no program for both kinds of Mac: a shared
// runtime (trayzero-cli) runs the compiled code for one of them. This starts
// the runtime with the right one, from the app's own folder even when called
// through a link, since assistant approvals are stored by path.
#include <limits.h>
#include <mach-o/dyld.h>
#include <spawn.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#if defined(__arm64__)
#define CODE "trayzero-cli-arm64.aot"
static cpu_type_t cpu = CPU_TYPE_ARM64;
#else
#define CODE "trayzero-cli-x86_64.aot"
static cpu_type_t cpu = CPU_TYPE_X86_64;
#endif

extern char **environ;

static int fail(const char *message) {
  fprintf(stderr, "trayzero: %s\n", message);
  return 1;
}

int main(int argc, char **argv) {
  char called[PATH_MAX], self[PATH_MAX];
  uint32_t size = sizeof(called);
  if (_NSGetExecutablePath(called, &size) != 0 || !realpath(called, self)) {
    return fail("Trayzero couldn't find its own folder.");
  }
  *strrchr(self, '/') = '\0';

  if (argc < 2) {
    char app[PATH_MAX + 8];
    snprintf(app, sizeof(app), "%s/../..", self);
    char *open[] = {"open", realpath(app, self), NULL};
    if (open[1]) execv("/usr/bin/open", open);
    return fail("Trayzero couldn't open.");
  }

  // Dart's runtime is built for macOS 14; the app itself runs on older ones.
  if (__builtin_available(macOS 14.0, *)) {
  } else {
    return fail("The command needs macOS 14 or later.");
  }

  char runtime[PATH_MAX + 32], code[PATH_MAX + 32];
  snprintf(runtime, sizeof(runtime), "%s/trayzero-cli", self);
  snprintf(code, sizeof(code), "%s/" CODE, self);
  if (access(runtime, X_OK) != 0 || access(code, R_OK) != 0) {
    return fail("The command line tool is missing. Reinstall Trayzero, then "
                "try again.");
  }

  char **args = calloc((size_t)argc + 2, sizeof(char *));
  if (!args) return fail("Out of memory.");
  args[0] = runtime;
  args[1] = code;
  memcpy(args + 2, argv + 1, (size_t)argc * sizeof(char *));

  // Replaces this process, as exec does, but with the same half of the
  // runtime as the code chosen above.
  posix_spawnattr_t attributes;
  posix_spawnattr_init(&attributes);
  posix_spawnattr_setflags(&attributes, POSIX_SPAWN_SETEXEC);
  posix_spawnattr_setbinpref_np(&attributes, 1, &cpu, NULL);
  posix_spawn(NULL, runtime, NULL, &attributes, args, environ);
  free(args);
  return fail("The command line tool couldn't start. Reinstall Trayzero, "
              "then try again.");
}
