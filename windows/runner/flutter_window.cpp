#include "flutter_window.h"

#include <optional>

#include "flutter/generated_plugin_registrant.h"

namespace {

constexpr char kAccentChannel[] = "assetvault_m4/accent";

// Reads the Windows personalization accent color as 0xAARRGGBB.
// The DWM registry value is stored as 0xAABBGGRR; falls back to the system
// highlight color when the value is unavailable. Read-only: never writes.
int64_t ReadAccentColorArgb() {
  DWORD value = 0;
  DWORD size = sizeof(value);
  DWORD type = 0;
  if (::RegGetValueW(HKEY_CURRENT_USER, L"Software\\Microsoft\\Windows\\Dwm",
                     L"AccentColor", RRF_RT_REG_DWORD, &type, &value,
                     &size) == ERROR_SUCCESS) {
    const int64_t alpha = (value >> 24) & 0xFF;
    const int64_t blue = (value >> 16) & 0xFF;
    const int64_t green = (value >> 8) & 0xFF;
    const int64_t red = value & 0xFF;
    return (alpha << 24) | (red << 16) | (green << 8) | blue;
  }

  const COLORREF highlight = ::GetSysColor(COLOR_HIGHLIGHT);
  return (int64_t{0xFF} << 24) | (static_cast<int64_t>(GetRValue(highlight)) << 16) |
         (static_cast<int64_t>(GetGValue(highlight)) << 8) |
         static_cast<int64_t>(GetBValue(highlight));
}

}  // namespace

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
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  accent_channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      flutter_controller_->engine()->messenger(), kAccentChannel,
      &flutter::StandardMethodCodec::GetInstance());
  accent_channel_->SetMethodCallHandler(
      [](const flutter::MethodCall<flutter::EncodableValue>& call,
         std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
        if (call.method_name() == "getAccentColor") {
          result->Success(flutter::EncodableValue(ReadAccentColorArgb()));
        } else {
          result->NotImplemented();
        }
      });

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  if (accent_channel_) {
    accent_channel_ = nullptr;
  }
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

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
