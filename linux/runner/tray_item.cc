#include "tray_item.h"

#include <dlfcn.h>
#include <gtk/gtk.h>

#include <string>

namespace {

constexpr char kNotificationId[] = "assistant-in-use";

// From libappindicator/app-indicator.h, whose ABI has not changed since 2010.
struct AppIndicator;
constexpr int kCategoryApplicationStatus = 0;
constexpr int kStatusPassive = 0;
constexpr int kStatusActive = 1;
using NewIndicator = AppIndicator* (*)(const gchar* id,
                                       const gchar* icon,
                                       int category);
using SetStatus = void (*)(AppIndicator* indicator, int status);
using SetMenu = void (*)(AppIndicator* indicator, GtkMenu* menu);
using SetText = void (*)(AppIndicator* indicator, const gchar* text);

struct Tray {
  GApplication* application = nullptr;
  void (*open)() = nullptr;
  void (*quit)() = nullptr;

  bool visible = false;
  std::string title;
  std::string open_label;
  std::string quit_label;

  AppIndicator* indicator = nullptr;
  SetStatus set_status = nullptr;
  SetText set_title = nullptr;
  GtkWidget* title_item = nullptr;
  GtkWidget* open_item = nullptr;
  GtkWidget* quit_item = nullptr;

  bool in_use = false;
  // The notification on show, or "".
  std::string notified;
};

Tray tray;

void open_cb() { tray.open(); }
void quit_cb() { tray.quit(); }

std::string icon_path() {
  g_autofree gchar* exe = g_file_read_link("/proc/self/exe", nullptr);
  if (exe == nullptr) return "app.cleartray";
  g_autofree gchar* folder = g_path_get_dirname(exe);
  return std::string(folder) +
         "/data/flutter_assets/assets/icon/app-icons/amber.png";
}

GtkWidget* append_item(GtkWidget* menu, void (*activated)()) {
  GtkWidget* item = gtk_menu_item_new_with_label("");
  if (activated != nullptr) {
    g_signal_connect_swapped(item, "activate", G_CALLBACK(activated), nullptr);
  } else {
    gtk_widget_set_sensitive(item, FALSE);
  }
  gtk_menu_shell_append(GTK_MENU_SHELL(menu), item);
  return item;
}

void create_indicator() {
  void* library = nullptr;
  for (const char* name :
       {"libayatana-appindicator3.so.1", "libappindicator3.so.1"}) {
    library = dlopen(name, RTLD_NOW | RTLD_LOCAL);
    if (library != nullptr) break;
  }
  if (library == nullptr) return;
  const auto create =
      reinterpret_cast<NewIndicator>(dlsym(library, "app_indicator_new"));
  const auto set_menu =
      reinterpret_cast<SetMenu>(dlsym(library, "app_indicator_set_menu"));
  tray.set_status =
      reinterpret_cast<SetStatus>(dlsym(library, "app_indicator_set_status"));
  tray.set_title =
      reinterpret_cast<SetText>(dlsym(library, "app_indicator_set_title"));
  if (create == nullptr || set_menu == nullptr || tray.set_status == nullptr ||
      tray.set_title == nullptr) {
    return;
  }

  GtkWidget* menu = gtk_menu_new();
  tray.title_item = append_item(menu, nullptr);
  gtk_menu_shell_append(GTK_MENU_SHELL(menu), gtk_separator_menu_item_new());
  tray.open_item = append_item(menu, open_cb);
  tray.quit_item = append_item(menu, quit_cb);
  gtk_widget_show_all(menu);
  tray.indicator =
      create("trayzero", icon_path().c_str(), kCategoryApplicationStatus);
  set_menu(tray.indicator, GTK_MENU(menu));
}

void withdraw_notification() {
  if (tray.notified.empty()) return;
  tray.notified.clear();
  g_application_withdraw_notification(tray.application, kNotificationId);
}

void notify() {
  if (tray.notified == tray.title) return;
  tray.notified = tray.title;
  g_autoptr(GNotification) notification =
      g_notification_new(tray.title.c_str());
  g_notification_set_priority(notification, G_NOTIFICATION_PRIORITY_LOW);
  g_notification_add_button(notification, tray.open_label.c_str(),
                            "app.open-window");
  g_notification_add_button(notification, tray.quit_label.c_str(),
                            "app.quit-background");
  g_application_send_notification(tray.application, kNotificationId,
                                  notification);
}

void tray_host_checked_cb(GObject* bus, GAsyncResult* result, gpointer) {
  g_autoptr(GVariant) reply =
      g_dbus_connection_call_finish(G_DBUS_CONNECTION(bus), result, nullptr);
  bool has_tray = false;
  if (reply != nullptr) {
    g_autoptr(GVariant) value = nullptr;
    g_variant_get(reply, "(v)", &value);
    has_tray = g_variant_is_of_type(value, G_VARIANT_TYPE_BOOLEAN) &&
               g_variant_get_boolean(value);
  }
  if (has_tray && tray.indicator != nullptr) {
    withdraw_notification();
  } else if (tray.visible && tray.in_use) {
    notify();
  }
}

// Asks whether the desktop shows tray items, and notifies if it does not.
void notify_without_tray() {
  GDBusConnection* bus = g_application_get_dbus_connection(tray.application);
  if (bus == nullptr) return;
  g_dbus_connection_call(
      bus, "org.kde.StatusNotifierWatcher", "/StatusNotifierWatcher",
      "org.freedesktop.DBus.Properties", "Get",
      g_variant_new("(ss)", "org.kde.StatusNotifierWatcher",
                    "IsStatusNotifierHostRegistered"),
      G_VARIANT_TYPE("(v)"), G_DBUS_CALL_FLAGS_NO_AUTO_START, 2000, nullptr,
      tray_host_checked_cb, nullptr);
}

}  // namespace

void tray_item_init(GApplication* application,
                    void (*open)(),
                    void (*quit)()) {
  tray.application = application;
  tray.open = open;
  tray.quit = quit;
  // For the notification's buttons.
  const struct {
    const char* name;
    void (*run)();
  } actions[] = {{"open-window", open_cb}, {"quit-background", quit_cb}};
  for (const auto& action : actions) {
    g_autoptr(GSimpleAction) entry = g_simple_action_new(action.name, nullptr);
    g_signal_connect_swapped(entry, "activate", G_CALLBACK(action.run),
                             nullptr);
    g_action_map_add_action(G_ACTION_MAP(application), G_ACTION(entry));
  }
  create_indicator();
}

void tray_item_show(const char* title,
                    const char* open_label,
                    const char* quit_label,
                    gboolean in_use) {
  if (tray.application == nullptr) return;
  tray.visible = true;
  tray.title = title;
  tray.open_label = open_label;
  tray.quit_label = quit_label;
  tray.in_use = in_use;
  if (tray.indicator != nullptr) {
    gtk_menu_item_set_label(GTK_MENU_ITEM(tray.title_item), title);
    gtk_menu_item_set_label(GTK_MENU_ITEM(tray.open_item), open_label);
    gtk_menu_item_set_label(GTK_MENU_ITEM(tray.quit_item), quit_label);
    tray.set_title(tray.indicator, title);
    tray.set_status(tray.indicator, kStatusActive);
  }
  if (in_use) {
    notify_without_tray();
  } else {
    withdraw_notification();
  }
}

void tray_item_hide() {
  if (!tray.visible) return;
  tray.visible = false;
  if (tray.indicator != nullptr) {
    tray.set_status(tray.indicator, kStatusPassive);
  }
  withdraw_notification();
}
