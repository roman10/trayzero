import Cocoa
import FlutterMacOS

/// Finds Claude Desktop and opens Trayzero's MCP bundle in it (ADR 0023 §2),
/// whatever app the person uses for other `.mcpb` files.
///
/// Flutter talks to it over `app.trayzero/assistant_setup`:
/// - `claudeDesktopInstalled` → Bool
/// - `openInClaudeDesktop(path)` → Bool, whether Claude Desktop took the file
final class AssistantSetupChannel {
  private static let claudeDesktopId = "com.anthropic.claudefordesktop"

  private let channel: FlutterMethodChannel

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(
      name: "app.trayzero/assistant_setup", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      let claude = NSWorkspace.shared.urlForApplication(
        withBundleIdentifier: Self.claudeDesktopId)
      switch call.method {
      case "claudeDesktopInstalled":
        result(claude != nil)
      case "openInClaudeDesktop":
        guard let path = call.arguments as? String, let claude else { return result(false) }
        // The save panel gave this process access to the file; opening it
        // passes that access on.
        NSWorkspace.shared.open(
          [URL(fileURLWithPath: path)], withApplicationAt: claude,
          configuration: NSWorkspace.OpenConfiguration()
        ) { _, error in
          DispatchQueue.main.async { result(error == nil) }
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
