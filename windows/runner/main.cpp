#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include "app_contract.h"
#include "app_identity.h"
#include "assistant_host.h"
#include "flutter_window.h"
#include "utils.h"

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  constexpr wchar_t kTitle[] = TRAYZERO_WIDEN(TRAYZERO_APP_NAME);
  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();
  // A background start for an AI assistant (ADR 0023) ends here if it may not
  // go on.
  AssistantHost& assistant = AssistantHost::Get();
  assistant.TakeArguments(&command_line_arguments);
  const int refused = assistant.RefusedStart();
  if (refused != 0) {
    return refused;
  }

  HANDLE app_instance = nullptr;
  for (int attempt = 0;; attempt++) {
    app_instance = CreateMutexW(
        nullptr, FALSE, L"Local\\" TRAYZERO_WIDEN(TRAYZERO_APP_ID));
    if (app_instance == nullptr) {
      return EXIT_FAILURE;
    }
    if (GetLastError() != ERROR_ALREADY_EXISTS) {
      break;
    }
    CloseHandle(app_instance);
    if (assistant.IsBackgroundStart()) {
      return kTrayzeroExitAlreadyRunning;
    }
    HWND existing = FindWindowW(Win32Window::kWindowClassName, kTitle);
    if (existing != nullptr) {
      if (!IsWindowVisible(existing)) {
        AssistantHost::AskToShow(existing);
        return EXIT_SUCCESS;
      }
      if (IsIconic(existing)) {
        ShowWindow(existing, SW_RESTORE);
      }
      SetForegroundWindow(existing);
      return EXIT_SUCCESS;
    }
    // That copy is starting, or quitting and about to make room.
    if (attempt == 30) {
      return EXIT_SUCCESS;
    }
    Sleep(100);
  }

  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1120, 720);
  if (!window.Create(kTitle, origin, size)) {
    CloseHandle(app_instance);
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::CoUninitialize();
  CloseHandle(app_instance);
  return EXIT_SUCCESS;
}
