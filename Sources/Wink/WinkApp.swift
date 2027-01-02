import AppKit

@main
enum WinkEntry {
    @MainActor
    static func main() {
        let arguments = CommandLine.arguments
        // Wrappers installed by older versions must never start a second menu bar app.
        guard arguments.dropFirst().first != "--browser-bridge" else { return }
        if arguments.contains("--smoke-test") && !arguments.contains("--show-windows")
            && !arguments.contains("--interactive")
        {
            // Run before installing the app delegate or starting the reminder timer.
            let failures = AppModel.smokeTestFailures() + AppDelegate.backgroundSmokeTestFailures()
            guard failures.isEmpty else {
                fputs("Wink background smoke test failed: \(failures.joined(separator: ", ")).\n", stderr)
                exit(EXIT_FAILURE)
            }
            print("Wink background smoke test passed.")
            return
        }
        // AppDelegate owns the settings window and hosts its SwiftUI views.
        let application = NSApplication.shared
        let delegate = AppDelegate()
        application.delegate = delegate
        withExtendedLifetime(delegate) {
            application.run()
        }
    }
}
