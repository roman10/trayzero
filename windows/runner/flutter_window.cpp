#include "flutter_window.h"

#include <optional>

#include "assistant_host.h"
#include "flutter/generated_plugin_registrant.h"

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  AssistantHost::Get().Attach(flutter_controller_->engine()->messenger(),
                              GetHandle());
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    // A background start for an AI assistant (ADR 0023) shows no window.
    if (!AssistantHost::Get().InBackground()) {
      this->Show();
    }
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  AssistantHost::Get().Detach();
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  if (AssistantHost::Get().HandleMessage(message, wparam, lparam)) {
    return 0;
  }

  switch (message) {
    case WM_DESTROY:
      // Leave without taking the engine down. Since Flutter 3.50 draws with
      // Impeller, that crashed about one quit in ten (0xC0000005); Linux
      // leaves the same way (linux/runner/main.cc). Before it agreed to quit,
      // Flutter closed the database and the AI assistant socket
      // (TrayzeroBinding.beforeExit). A window that failed to open has no
      // controller here, and still ends with an error.
      if (flutter_controller_) {
        AssistantHost::Get().Detach();
        ::TerminateProcess(::GetCurrentProcess(), EXIT_SUCCESS);
      }
      break;

    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
