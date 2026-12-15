import AppKit
import SwiftUI

/// Einstiegspunkt. `--symbol <datei.png>` schreibt nur das Programmsymbol (für scripts/baue-app.sh).
@main
enum Start {
    @MainActor
    static func main() {
        let argumente = CommandLine.arguments
        if let i = argumente.firstIndex(of: "--symbol"), i + 1 < argumente.count {
            guard let daten = PixelKunst.symbolPNG() else { exit(1) }
            do {
                try daten.write(to: URL(fileURLWithPath: argumente[i + 1]))
                exit(0)
            } catch {
                exit(1)
            }
        }
        PixelschieberApp.main()
    }
}

struct PixelschieberApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup("Pixelschieber") {
            Hauptansicht()
                .frame(minWidth: 760, minHeight: 580)
        }
        .defaultSize(width: 960, height: 720)
        .commands {
            CommandGroup(replacing: .newItem) {}
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Nötig, wenn die App ohne .app-Paket (z. B. mit `swift run`) gestartet wird.
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        NSApp.applicationIconImage = PixelKunst.nsBild(PixelKunst.spieler, skala: 32)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}
