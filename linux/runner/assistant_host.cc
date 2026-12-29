#include "assistant_host.h"

#include <errno.h>
#include <fcntl.h>
#include <glib-unix.h>
#include <signal.h>
#include <string.h>
#include <unistd.h>
#ifdef GDK_WINDOWING_X11
#include <gdk/gdkx.h>
#endif

#include <string>

#include "app_contract.h"
#include "app_identity.h"
#include "linux_paths.h"
#include "tray_item.h"

namespace {

// After a background start, quit this long after the last client leaves...
constexpr guint kIdleQuitMs = 10 * 1000;
// ...or this long after the start if no client ever connects.
constexpr guint kFirstClientGraceMs = 60 * 1000;

struct Host {
  bool background = false;
  bool window_shown = false;
  int lock_fd = -1;

  GtkWindow* window = nullptr;
  FlMethodChannel* channel = nullptr;
  guint quit_timer = 0;

  int64_t connections = 0;
  std::string clients;
  std::string in_use_label = "Trayzero \xC2\xB7 in use by {clients}";
  std::string open_label = "Open Trayzero";
  std::string quit_label = "Quit Trayzero";
};

Host host;

// ---------- State ----------

std::string own_folder() {
  g_autofree gchar* exe = g_file_read_link("/proc/self/exe", nullptr);
  if (exe == nullptr) return "";
  g_autofree gchar* folder = g_path_get_dirname(exe);
  return folder;
}

std::string helper_path() {
  const std::string path = own_folder() + "/" TRAYZERO_HELPER_NAME;
  return g_file_test(path.c_str(), G_FILE_TEST_IS_EXECUTABLE) ? path : "";
}

// Flatpak and Snap keep other apps from starting the helper or reaching its
// socket, and an AppImage has a new path each time. Asked of this process's
// own path: a client packaged that way passes its variables on.
bool in_unsupported_package() {
  const std::string folder = own_folder() + "/";
  const gchar* app_dir = g_getenv("APPDIR");
  return g_file_test("/.flatpak-info", G_FILE_TEST_EXISTS) ||
         g_str_has_prefix(folder.c_str(), "/snap/") ||
         (app_dir != nullptr && *app_dir != '\0' &&
          g_str_has_prefix(folder.c_str(), app_dir));
}

std::string socket_path() {
  const std::string folder = TrayzeroSocketDir();
  return folder.empty() ? "" : folder + "/" TRAYZERO_SOCKET_NAME;
}

// Why this copy cannot offer assistants, as a stable code for Flutter, or
// null.
const char* unavailable_reason() {
  if (in_unsupported_package()) return "unsupportedPackage";
  if (helper_path().empty()) return "helperMissing";
  const std::string socket = socket_path();
  if (socket.empty()) return "noPrivateFolder";
  if (socket.size() > kTrayzeroMaxSocketPathBytes) return "socketPathTooLong";
  return nullptr;
}

// The switch is a file beside the database, so a background start that finds
// another data folder (another XDG_DATA_HOME) finds assistants off there.
std::string enabled_file() { return TrayzeroDataDir() + "/assistants-enabled"; }

bool is_enabled() {
  return g_file_test(enabled_file().c_str(), G_FILE_TEST_EXISTS);
}

bool set_enabled(bool enabled, GError** error) {
  const std::string file = enabled_file();
  if (enabled) return g_file_set_contents(file.c_str(), "", 0, error);
  if (unlink(file.c_str()) == 0 || errno == ENOENT) return true;
  g_set_error_literal(error, G_FILE_ERROR, g_file_error_from_errno(errno),
                      g_strerror(errno));
  return false;
}

FlValue* string_or_null(const std::string& value) {
  return value.empty() ? fl_value_new_null()
                       : fl_value_new_string(value.c_str());
}

FlValue* new_state() {
  const bool enabled = is_enabled();
  const char* reason = unavailable_reason();
  FlValue* state = fl_value_new_map();
  fl_value_set_string_take(state, "enabled", fl_value_new_bool(enabled));
  fl_value_set_string_take(state, "backgroundLaunch",
                           fl_value_new_bool(host.background));
  fl_value_set_string_take(
      state, "socketPath",
      string_or_null(enabled && reason == nullptr ? socket_path() : ""));
  fl_value_set_string_take(state, "helperPath", string_or_null(helper_path()));
  fl_value_set_string_take(state, "available",
                           fl_value_new_bool(reason == nullptr));
  fl_value_set_string_take(state, "unavailableReason",
                           string_or_null(reason == nullptr ? "" : reason));
  return state;
}

// ---------- One copy per data folder ----------

gboolean show_requested_cb(gpointer) {
  assistant_host_show_window();
  return G_SOURCE_CONTINUE;
}

// Takes the lock for the life of the process. FALSE if another copy has it,
// with that copy's pid in [holder] (0 if unknown).
bool try_lock_data(pid_t* holder) {
  if (host.lock_fd < 0) {
    // Another copy signals whoever holds the lock, so be ready first.
    g_unix_signal_add(SIGUSR1, show_requested_cb, nullptr);
    const std::string folder = TrayzeroDataDir();
    if (!folder.empty() && MakePrivateDirs(folder)) {
      host.lock_fd = open((folder + "/instance.lock").c_str(),
                          O_RDWR | O_CREAT | O_CLOEXEC, 0600);
    }
    if (host.lock_fd < 0) {
      g_warning("instance lock unavailable: %s", g_strerror(errno));
      return true;
    }
  }
  struct flock lock = {};
  lock.l_type = F_WRLCK;
  lock.l_whence = SEEK_SET;
  if (fcntl(host.lock_fd, F_SETLK, &lock) == 0) return true;
  // Anything else (a file system without locks) must not keep the app shut.
  if (errno != EACCES && errno != EAGAIN) return true;
  if (fcntl(host.lock_fd, F_GETLK, &lock) == 0 && lock.l_type != F_UNLCK) {
    *holder = lock.l_pid;
  }
  return false;
}

// ---------- Background start ----------

// Some MCP clients start the helper with little more than HOME and PATH.
// Without a display, take what the desktop session gave systemd.
void import_session_environment() {
  if (g_getenv("DISPLAY") != nullptr ||
      g_getenv("WAYLAND_DISPLAY") != nullptr) {
    return;
  }
  const std::string runtime = "/run/user/" + std::to_string(geteuid());
  if (g_file_test(runtime.c_str(), G_FILE_TEST_IS_DIR)) {
    g_setenv("XDG_RUNTIME_DIR", runtime.c_str(), FALSE);
  }
  const gchar* command[] = {"systemctl", "--user", "show-environment", nullptr};
  g_autofree gchar* output = nullptr;
  if (!g_spawn_sync(nullptr, const_cast<gchar**>(command), nullptr,
                    static_cast<GSpawnFlags>(G_SPAWN_SEARCH_PATH |
                                             G_SPAWN_STDERR_TO_DEV_NULL),
                    nullptr, nullptr, &output, nullptr, nullptr, nullptr) ||
      output == nullptr) {
    return;
  }
  g_auto(GStrv) lines = g_strsplit(output, "\n", -1);
  for (gchar** line = lines; *line != nullptr; line++) {
    g_auto(GStrv) pair = g_strsplit(*line, "=", 2);
    // Values with special characters come as $'...'; none is needed here.
    if (g_strv_length(pair) == 2 && *pair[0] != '\0' &&
        !g_str_has_prefix(pair[1], "$'")) {
      g_setenv(pair[0], pair[1], FALSE);
    }
  }
}

void request_quit() {
  // The same path as the window's close button: Flutter is asked first and
  // closes the database (TrayzeroBinding).
  if (host.window != nullptr) gtk_window_close(host.window);
}

gboolean quit_timer_cb(gpointer) {
  g_message("no AI assistant connected; quitting");
  request_quit();
  // Asks again if this did not end the process.
  host.quit_timer = g_timeout_add(kIdleQuitMs, quit_timer_cb, nullptr);
  return G_SOURCE_REMOVE;
}

void cancel_quit() {
  if (host.quit_timer != 0) g_source_remove(host.quit_timer);
  host.quit_timer = 0;
}

void schedule_quit(guint delay_ms) {
  cancel_quit();
  host.quit_timer = g_timeout_add(delay_ms, quit_timer_cb, nullptr);
}

// The tray item exists only while running in the background: it is how to
// see, open or quit a Trayzero without a window.
void update_tray() {
  if (!assistant_host_in_background()) {
    tray_item_hide();
    return;
  }
  std::string title = TRAYZERO_APP_NAME;
  if (!host.clients.empty()) {
    title = host.in_use_label;
    const std::string placeholder = "{clients}";
    const size_t at = title.find(placeholder);
    if (at != std::string::npos) {
      title.replace(at, placeholder.size(), host.clients);
    }
  }
  tray_item_show(title.c_str(), host.open_label.c_str(),
                 host.quit_label.c_str(), host.connections > 0);
}

// ---------- Channel ----------

void set_connections(int64_t count, FlValue* clients) {
  const bool had_clients = host.connections > 0;
  host.connections = count;
  host.clients.clear();
  if (count > 0 && clients != nullptr &&
      fl_value_get_type(clients) == FL_VALUE_TYPE_LIST) {
    for (size_t i = 0; i < fl_value_get_length(clients); i++) {
      FlValue* name = fl_value_get_list_value(clients, i);
      if (fl_value_get_type(name) != FL_VALUE_TYPE_STRING) continue;
      if (!host.clients.empty()) host.clients += ", ";
      host.clients += fl_value_get_string(name);
    }
  }
  update_tray();
  if (!assistant_host_in_background()) return;
  if (count > 0) {
    cancel_quit();
  } else if (had_clients) {
    // Not for a 0 reported before the first client: that one still has
    // kFirstClientGraceMs to connect.
    schedule_quit(kIdleQuitMs);
  }
}

void set_label(FlValue* labels, const char* key, std::string* label) {
  FlValue* value = fl_value_lookup_string(labels, key);
  if (value != nullptr && fl_value_get_type(value) == FL_VALUE_TYPE_STRING &&
      *fl_value_get_string(value) != '\0') {
    *label = fl_value_get_string(value);
  }
}

FlMethodResponse* bad_arguments(const char* expected) {
  return FL_METHOD_RESPONSE(
      fl_method_error_response_new("bad_args", expected, nullptr));
}

FlMethodResponse* success(FlValue* value) {
  return FL_METHOD_RESPONSE(fl_method_success_response_new(value));
}

FlMethodResponse* handle_call(const gchar* method, FlValue* args) {
  if (strcmp(method, "getState") == 0) {
    g_autoptr(FlValue) state = new_state();
    return success(state);
  }
  if (strcmp(method, "setEnabled") == 0) {
    if (fl_value_get_type(args) != FL_VALUE_TYPE_BOOL) {
      return bad_arguments("setEnabled expects a bool");
    }
    g_autoptr(GError) error = nullptr;
    if (!set_enabled(fl_value_get_bool(args), &error)) {
      return FL_METHOD_RESPONSE(
          fl_method_error_response_new("not_saved", error->message, nullptr));
    }
    g_autoptr(FlValue) state = new_state();
    return success(state);
  }
  if (strcmp(method, "showWindow") == 0) {
    assistant_host_show_window();
    return success(nullptr);
  }
  const bool has_map = fl_value_get_type(args) == FL_VALUE_TYPE_MAP;
  if (strcmp(method, "setConnections") == 0) {
    FlValue* count = has_map ? fl_value_lookup_string(args, "count") : nullptr;
    if (count == nullptr || fl_value_get_type(count) != FL_VALUE_TYPE_INT) {
      return bad_arguments("setConnections expects {count, clients}");
    }
    set_connections(fl_value_get_int(count),
                    fl_value_lookup_string(args, "clients"));
    return success(nullptr);
  }
  if (strcmp(method, "setStatusLabels") == 0) {
    if (!has_map) return bad_arguments("setStatusLabels expects a map");
    set_label(args, "inUse", &host.in_use_label);
    set_label(args, "open", &host.open_label);
    set_label(args, "quit", &host.quit_label);
    update_tray();
    return success(nullptr);
  }
  return FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
}

void method_call_cb(FlMethodChannel*, FlMethodCall* call, gpointer) {
  g_autoptr(FlMethodResponse) response = handle_call(
      fl_method_call_get_name(call), fl_method_call_get_args(call));
  g_autoptr(GError) error = nullptr;
  if (!fl_method_call_respond(call, response, &error)) {
    g_warning("Failed to answer Flutter: %s", error->message);
  }
}

}  // namespace

void assistant_host_prepare(int* argc, char** argv) {
  int kept = 1;
  for (int i = 1; i < *argc; i++) {
    if (strcmp(argv[i], TRAYZERO_BACKGROUND_FLAG) == 0) {
      host.background = true;
    } else {
      argv[kept++] = argv[i];
    }
  }
  if (!host.background) return;
  argv[kept] = nullptr;
  *argc = kept;

  import_session_environment();
  pid_t holder = 0;
  if (unavailable_reason() != nullptr) exit(kTrayzeroExitUnavailable);
  if (!is_enabled()) exit(kTrayzeroExitTurnedOff);
  if (!try_lock_data(&holder)) exit(kTrayzeroExitAlreadyRunning);
  if (!gtk_init_check(nullptr, nullptr)) exit(kTrayzeroExitNoDisplay);
}

void assistant_host_leave_if_background() {
  if (host.background) exit(kTrayzeroExitAlreadyRunning);
}

gboolean assistant_host_claim_data() {
  pid_t holder = 0;
  // A background start took the lock in assistant_host_prepare().
  if (try_lock_data(&holder)) return TRUE;
  if (holder > 0) kill(holder, SIGUSR1);
  // Unless that copy was quitting: then this one takes over.
  for (int i = 0; i < 30; i++) {
    g_usleep(100 * 1000);
    if (try_lock_data(&holder)) return TRUE;
  }
  return FALSE;
}

void assistant_host_attach(GApplication* application,
                           GtkWindow* window,
                           FlView* view) {
  host.window = window;
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  host.channel = fl_method_channel_new(
      fl_engine_get_binary_messenger(fl_view_get_engine(view)),
      "app.trayzero/assistant", FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(host.channel, method_call_cb,
                                            nullptr, nullptr);
  if (!assistant_host_in_background()) return;
  g_message("background start for an AI assistant");
  tray_item_init(application, assistant_host_show_window, request_quit);
  update_tray();
  schedule_quit(kFirstClientGraceMs);
}

gboolean assistant_host_in_background() {
  return host.background && !host.window_shown;
}

void assistant_host_show_window() {
  host.window_shown = true;
  cancel_quit();
  if (host.window == nullptr) return;
  update_tray();
  gtk_widget_show(GTK_WIDGET(host.window));
  guint32 time = GDK_CURRENT_TIME;
#ifdef GDK_WINDOWING_X11
  // Window managers keep back a window raised without a recent time.
  GdkWindow* surface = gtk_widget_get_window(GTK_WIDGET(host.window));
  if (GDK_IS_X11_WINDOW(surface)) time = gdk_x11_get_server_time(surface);
#endif
  gtk_window_present_with_time(host.window, time);
}

void assistant_host_shutdown() {
  cancel_quit();
  host.window = nullptr;
  tray_item_hide();
  g_clear_object(&host.channel);
}
