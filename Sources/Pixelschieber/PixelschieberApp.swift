import AppKit
import SwiftUI

/// Einstiegspunkt.
/// `--symbol <datei.png>` schreibt nur das Programmsymbol (für scripts/baue-app.sh).
/// `--selbsttest <ordner>` erzeugt alle Grafiken (PNG) und Klänge (WAV), prüft sie und beendet sich.
@main
enum Start {
    @MainActor
    static func main() {
        let argumente = CommandLine.arguments
        if let i = argumente.firstIndex(of: "--symbol"), i + 1 < argumente.count {
            guard let daten = Grafik.symbolPNG() else { exit(1) }
            do {
                try daten.write(to: URL(fileURLWithPath: argumente[i + 1]))
                exit(0)
            } catch {
                exit(1)
            }
        }
        if let i = argumente.firstIndex(of: "--selbsttest"), i + 1 < argumente.count {
            exit(Selbsttest.laufe(ordner: URL(fileURLWithPath: argumente[i + 1])) ? 0 : 1)
        }
        PixelschieberApp.main()
    }
}

struct PixelschieberApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup("Pixelschieber") {
            Hauptansicht()
                .frame(minWidth: 900, minHeight: 600)
        }
        .defaultSize(width: 1240, height: 900)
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
        NSApp.applicationIconImage = Grafik.symbolPNG(kante: 512).flatMap { NSImage(data: $0) }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}
