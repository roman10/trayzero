#include "assistant_host.h"

#include <flutter/standard_method_codec.h>

#include <algorithm>
#include <variant>

#include "app_contract.h"
#include "app_identity.h"
#include "resource.h"
#include "windows_paths.h"

namespace {

using flutter::EncodableList;
using flutter::EncodableMap;
using flutter::EncodableValue;

// After a background start, quit this long after the last client leaves...
constexpr UINT kIdleQuitMs = 10 * 1000;
// ...or this long after the start if no client ever connects.
constexpr UINT kFirstClientGraceMs = 60 * 1000;

constexpr UINT_PTR kQuitTimer = 0x545A;
constexpr UINT kIconMessage = WM_APP + 0x545A;
constexpr UINT kOpenCommand = 1;
constexpr UINT kQuitCommand = 2;

// Removed by the uninstaller (installer.iss).
constexpr wchar_t kRegistryKey[] =
    L"Software\\" TRAYZERO_WIDEN(TRAYZERO_APP_NAME) L"\\Assistants";
constexpr wchar_t kEnabledValue[] = L"Enabled";

// Sent by a second start to the running copy. A named message, since window
// classes of other Flutter apps have the same name.
UINT ShowMessage() {
  static const UINT message = RegisterWindowMessageW(
      TRAYZERO_WIDEN(TRAYZERO_APP_ID) L".Show");
  return message;
}

bool IsEnabled() {
  DWORD value = 0;
  DWORD size = sizeof(value);
  return RegGetValueW(HKEY_CURRENT_USER, kRegistryKey, kEnabledValue,
                      RRF_RT_REG_DWORD, nullptr, &value,
                      &size) == ERROR_SUCCESS &&
         value != 0;
}

bool SetEnabled(bool enabled) {
  const DWORD value = enabled ? 1 : 0;
  return RegSetKeyValueW(HKEY_CURRENT_USER, kRegistryKey, kEnabledValue,
                         REG_DWORD, &value, sizeof(value)) == ERROR_SUCCESS;
}

std::string HelperPath() {
  const std::wstring path = OwnFolder() + TRAYZERO_WIDEN(TRAYZERO_HELPER_NAME) L".exe";
  return GetFileAttributesW(path.c_str()) == INVALID_FILE_ATTRIBUTES
             ? std::string()
             : ToUtf8(path);
}

std::string SocketPath() {
  const std::wstring folder = TrayzeroSocketDir();
  return folder.empty() ? std::string()
                        : ToUtf8(folder) + "\\" TRAYZERO_SOCKET_NAME;
}

// Why this copy cannot offer assistants, as a stable code for Flutter, or "".
std::string UnavailableReason() {
  if (HelperPath().empty()) return "helperMissing";
  const std::string socket = SocketPath();
  if (socket.empty()) return "noPrivateFolder";
  if (socket.size() > kTrayzeroMaxSocketPathBytes) return "socketPathTooLong";
  return "";
}

std::wstring FromUtf8(const std::string& text) {
  const int length = static_cast<int>(text.size());
  const int size =
      MultiByteToWideChar(CP_UTF8, 0, text.c_str(), length, nullptr, 0);
  if (size <= 0) return L"";
  std::wstring wide(static_cast<size_t>(size), L'\0');
  MultiByteToWideChar(CP_UTF8, 0, text.c_str(), length, &wide[0], size);
  return wide;
}

EncodableValue StringOrNull(const std::string& text) {
  return text.empty() ? EncodableValue() : EncodableValue(text);
}

// The value of [key] in [arguments] if that is a map that has it.
const EncodableValue* Lookup(const EncodableValue* arguments, const char* key) {
  const auto* map =
      arguments == nullptr ? nullptr : std::get_if<EncodableMap>(arguments);
  if (map == nullptr) return nullptr;
  const auto found = map->find(EncodableValue(std::string(key)));
  return found == map->end() ? nullptr : &found->second;
}

void ReadLabel(const EncodableValue* arguments,
               const char* key,
               std::wstring* label) {
  const EncodableValue* value = Lookup(arguments, key);
  const auto* text =
      value == nullptr ? nullptr : std::get_if<std::string>(value);
  if (text != nullptr && !text->empty()) *label = FromUtf8(*text);
}

// Menus show "&x" as an underlined x.
std::wstring MenuText(const std::wstring& text) {
  std::wstring escaped;
  for (const wchar_t c : text) {
    escaped += c;
    if (c == L'&') escaped += c;
  }
  return escaped;
}

}  // namespace

AssistantHost& AssistantHost::Get() {
  static AssistantHost host;
  return host;
}

AssistantHost::AssistantHost()
    : taskbar_created_message_(RegisterWindowMessageW(L"TaskbarCreated")) {}

void AssistantHost::TakeArguments(std::vector<std::string>* arguments) {
  const auto kept = std::remove(arguments->begin(), arguments->end(),
                                std::string(TRAYZERO_BACKGROUND_FLAG));
  background_ = kept != arguments->end();
  arguments->erase(kept, arguments->end());
}

int AssistantHost::RefusedStart() const {
  if (!background_) return 0;
  if (!UnavailableReason().empty()) return kTrayzeroExitUnavailable;
  if (!IsEnabled()) return kTrayzeroExitTurnedOff;
  return 0;
}

void AssistantHost::Attach(flutter::BinaryMessenger* messenger, HWND window) {
  window_ = window;
  channel_ = std::make_unique<flutter::MethodChannel<EncodableValue>>(
      messenger, "app.trayzero/assistant",
      &flutter::StandardMethodCodec::GetInstance());
  channel_->SetMethodCallHandler(
      [this](const auto& call, auto result) {
        HandleCall(call, std::move(result));
      });
  if (!InBackground()) return;
  UpdateIcon();
  ScheduleQuit(kFirstClientGraceMs);
}

void AssistantHost::Detach() {
  if (window_ == nullptr) return;
  KillTimer(window_, kQuitTimer);
  if (icon_added_) Shell_NotifyIconW(NIM_DELETE, &icon_);
  icon_added_ = false;
  channel_ = nullptr;
  window_ = nullptr;
}

void AssistantHost::ShowWindow() {
  window_shown_ = true;
  if (window_ == nullptr) return;
  KillTimer(window_, kQuitTimer);
  UpdateIcon();
  ::ShowWindow(window_, IsIconic(window_) ? SW_RESTORE : SW_SHOW);
  SetForegroundWindow(window_);
}

void AssistantHost::AskToShow(HWND window) {
  DWORD process = 0;
  GetWindowThreadProcessId(window, &process);
  // Only the program the person just started may bring a window forward.
  AllowSetForegroundWindow(process);
  PostMessageW(window, ShowMessage(), 0, 0);
}

bool AssistantHost::HandleMessage(UINT message, WPARAM wparam, LPARAM lparam) {
  if (window_ == nullptr) return false;
  if (message == ShowMessage()) {
    ShowWindow();
    return true;
  }
  if (message == taskbar_created_message_) {
    icon_added_ = false;
    UpdateIcon();
    return false;
  }
  if (message == WM_TIMER && wparam == kQuitTimer) {
    // The timer goes on, and asks again if this does not end the process.
    if (InBackground()) RequestQuit();
    return true;
  }
  if (message == kIconMessage) {
    if (LOWORD(lparam) == WM_LBUTTONUP) ShowWindow();
    if (LOWORD(lparam) == WM_RBUTTONUP) ShowMenu();
    return true;
  }
  return false;
}

void AssistantHost::HandleCall(
    const flutter::MethodCall<EncodableValue>& call,
    std::unique_ptr<flutter::MethodResult<EncodableValue>> result) {
  const std::string& method = call.method_name();
  const EncodableValue* arguments = call.arguments();
  if (method == "getState") {
    result->Success(State());
  } else if (method == "setEnabled") {
    const bool* enabled =
        arguments == nullptr ? nullptr : std::get_if<bool>(arguments);
    if (enabled == nullptr) {
      result->Error("bad_args", "setEnabled expects a bool");
    } else if (!SetEnabled(*enabled)) {
      result->Error("not_saved", "the setting could not be saved");
    } else {
      result->Success(State());
    }
  } else if (method == "setConnections") {
    const EncodableValue* count = Lookup(arguments, "count");
    if (count == nullptr || !(std::holds_alternative<int32_t>(*count) ||
                              std::holds_alternative<int64_t>(*count))) {
      result->Error("bad_args", "setConnections expects {count, clients}");
      return;
    }
    SetConnections(count->LongValue(), Lookup(arguments, "clients"));
    result->Success();
  } else if (method == "showWindow") {
    ShowWindow();
    result->Success();
  } else if (method == "setStatusLabels") {
    ReadLabel(arguments, "inUse", &in_use_label_);
    ReadLabel(arguments, "open", &open_label_);
    ReadLabel(arguments, "quit", &quit_label_);
    UpdateIcon();
    result->Success();
  } else {
    result->NotImplemented();
  }
}

EncodableValue AssistantHost::State() const {
  const bool enabled = IsEnabled();
  const std::string reason = UnavailableReason();
  const bool available = reason.empty();
  return EncodableValue(EncodableMap{
      {EncodableValue("enabled"), EncodableValue(enabled)},
      {EncodableValue("backgroundLaunch"), EncodableValue(background_)},
      {EncodableValue("socketPath"),
       StringOrNull(enabled && available ? SocketPath() : std::string())},
      {EncodableValue("helperPath"), StringOrNull(HelperPath())},
      {EncodableValue("available"), EncodableValue(available)},
      {EncodableValue("unavailableReason"), StringOrNull(reason)},
  });
}

void AssistantHost::SetConnections(int64_t count,
                                   const EncodableValue* clients) {
  const bool had_clients = connections_ > 0;
  connections_ = count;
  clients_.clear();
  const auto* names =
      clients == nullptr ? nullptr : std::get_if<EncodableList>(clients);
  if (count > 0 && names != nullptr) {
    for (const EncodableValue& value : *names) {
      const auto* name = std::get_if<std::string>(&value);
      if (name == nullptr) continue;
      if (!clients_.empty()) clients_ += L", ";
      clients_ += FromUtf8(*name);
    }
  }
  UpdateIcon();
  if (!InBackground()) return;
  if (count > 0) {
    KillTimer(window_, kQuitTimer);
  } else if (had_clients) {
    // Not for a 0 reported before the first client: that one still has
    // kFirstClientGraceMs to connect.
    ScheduleQuit(kIdleQuitMs);
  }
}

void AssistantHost::ScheduleQuit(UINT delay_ms) {
  SetTimer(window_, kQuitTimer, delay_ms, nullptr);
}

void AssistantHost::RequestQuit() {
  // The same path as the window's close button: Flutter is asked first and
  // closes the database (TrayzeroBinding).
  PostMessageW(window_, WM_CLOSE, 0, 0);
}

std::wstring AssistantHost::Title() const {
  if (clients_.empty()) return TRAYZERO_WIDEN(TRAYZERO_APP_NAME);
  const std::wstring placeholder = L"{clients}";
  std::wstring title = in_use_label_;
  const size_t at = title.find(placeholder);
  if (at != std::wstring::npos) {
    title.replace(at, placeholder.size(), clients_);
  }
  return title;
}

// The icon exists only while running in the background: it is how to see,
// open or quit a Trayzero without a window.
void AssistantHost::UpdateIcon() {
  if (!InBackground()) {
    if (icon_added_) Shell_NotifyIconW(NIM_DELETE, &icon_);
    icon_added_ = false;
    return;
  }
  icon_.cbSize = sizeof(icon_);
  icon_.hWnd = window_;
  icon_.uID = 1;
  icon_.uFlags = NIF_MESSAGE | NIF_ICON | NIF_TIP;
  icon_.uCallbackMessage = kIconMessage;
  icon_.hIcon =
      LoadIconW(GetModuleHandleW(nullptr), MAKEINTRESOURCEW(IDI_APP_ICON));
  wcsncpy_s(icon_.szTip, Title().c_str(), _TRUNCATE);
  if (icon_added_) {
    Shell_NotifyIconW(NIM_MODIFY, &icon_);
  } else {
    icon_added_ = Shell_NotifyIconW(NIM_ADD, &icon_) != 0;
  }
}

void AssistantHost::ShowMenu() {
  HMENU menu = CreatePopupMenu();
  if (menu == nullptr) return;
  AppendMenuW(menu, MF_STRING | MF_GRAYED, 0, MenuText(Title()).c_str());
  AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
  AppendMenuW(menu, MF_STRING, kOpenCommand, MenuText(open_label_).c_str());
  AppendMenuW(menu, MF_STRING, kQuitCommand, MenuText(quit_label_).c_str());
  POINT cursor = {};
  GetCursorPos(&cursor);
  // Without this the menu does not close when the person clicks elsewhere.
  SetForegroundWindow(window_);
  const int command =
      TrackPopupMenu(menu, TPM_RETURNCMD | TPM_NONOTIFY | TPM_RIGHTBUTTON,
                     cursor.x, cursor.y, 0, window_, nullptr);
  DestroyMenu(menu);
  // The menu runs its own message loop, during which the app may have quit.
  if (window_ == nullptr) return;
  if (command == static_cast<int>(kOpenCommand)) ShowWindow();
  if (command == static_cast<int>(kQuitCommand)) RequestQuit();
}
