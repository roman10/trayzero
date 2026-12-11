#ifndef RUNNER_ASSISTANT_HOST_H_
#define RUNNER_ASSISTANT_HOST_H_

#include <windows.h>

#include <shellapi.h>

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>

#include <cstdint>
#include <memory>
#include <string>
#include <vector>

// Native side of AI assistants on Windows (ADR 0023, section 2): the on/off
// switch, the socket folder, the background start requested by trayzero-mcp
// and its tray icon. Written without a Windows computer: Flutter offers none
// of it until `assistantsReadyOnWindows` (assistant_platforms.dart) is on, and
// with the setting off a background start ends at once.
class AssistantHost {
 public:
  static AssistantHost& Get();

  // Takes the helper's argument out of [arguments].
  void TakeArguments(std::vector<std::string>* arguments);

  // The exit code of a background start that must not go on, or 0.
  int RefusedStart() const;

  // TRUE while the app runs for assistants only, without a window.
  bool InBackground() const { return background_ && !window_shown_; }
  bool IsBackgroundStart() const { return background_; }

  // Connects the method channel `app.trayzero/assistant`.
  void Attach(flutter::BinaryMessenger* messenger, HWND window);
  void Detach();

  // Brings the window forward, also after a background start.
  void ShowWindow();

  // Asks the copy that owns [window] to show itself.
  static void AskToShow(HWND window);

  // True if [message] was for the tray icon or the quit timer.
  bool HandleMessage(UINT message, WPARAM wparam, LPARAM lparam);

 private:
  AssistantHost();

  void HandleCall(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);
  flutter::EncodableValue State() const;
  void SetConnections(int64_t count, const flutter::EncodableValue* clients);
  void ScheduleQuit(UINT delay_ms);
  void RequestQuit();
  void UpdateIcon();
  void ShowMenu();
  std::wstring Title() const;

  bool background_ = false;
  bool window_shown_ = false;
  HWND window_ = nullptr;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;
  NOTIFYICONDATAW icon_ = {};
  bool icon_added_ = false;

  // Explorer restarted and lost the icons.
  const UINT taskbar_created_message_;

  int64_t connections_ = 0;
  std::wstring clients_;
  std::wstring in_use_label_ = L"Trayzero \x00B7 in use by {clients}";
  std::wstring open_label_ = L"Open Trayzero";
  std::wstring quit_label_ = L"Quit Trayzero";
};

#endif  // RUNNER_ASSISTANT_HOST_H_
