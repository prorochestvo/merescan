import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }

  /// The Settings… menu item and ⌘,.
  @IBAction func openSettings(_ sender: Any?) {
    (mainFlutterWindow as? MainFlutterWindow)?.settingsHost?.open()
  }

  @IBAction func openHelp(_ sender: Any?) {
    NSWorkspace.shared.open(URL(string: "https://merescan.seilbekskindirov.dev/help.html")!)
  }

  @IBAction func openPrivacyPolicy(_ sender: Any?) {
    NSWorkspace.shared.open(URL(string: "https://merescan.seilbekskindirov.dev/privacy.html")!)
  }

  @IBAction func openFeedback(_ sender: Any?) {
    NSWorkspace.shared.open(URL(string: "https://merescan.seilbekskindirov.dev/help.html#h-contact")!)
  }
}
