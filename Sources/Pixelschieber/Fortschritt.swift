import Foundation
import SchiebeKern

/// Gelöste Level und Bestwerte, gespeichert in den Benutzereinstellungen.
final class Fortschritt: ObservableObject {
    private let speicher: UserDefaults
    @Published private(set) var bestwerte: [String: Int]

    init(speicher: UserDefaults = .standard) {
        self.speicher = speicher
        bestwerte = speicher.dictionary(forKey: "bestwerte") as? [String: Int] ?? [:]
    }

    func geloest(_ level: Level) -> Bool { bestwerte[level.name] != nil }

    func bestwert(_ level: Level) -> Int? { bestwerte[level.name] }

    /// Ein Level ist spielbar, wenn es das erste ist oder das vorherige gelöst wurde.
    func freigeschaltet(_ index: Int, in level: [Level]) -> Bool {
        index == 0 || geloest(level[index]) || geloest(level[index - 1])
    }

    /// Erstes ungelöstes Level (oder das letzte, wenn alles gelöst ist).
    func weiterspielen(in level: [Level]) -> Int {
        level.firstIndex { !geloest($0) } ?? max(0, level.count - 1)
    }

    /// Speichert das Ergebnis. Gibt `true` zurück, wenn es ein neuer Bestwert ist.
    @discardableResult
    func melde(_ level: Level, zuege: Int) -> Bool {
        if let alt = bestwerte[level.name], alt <= zuege { return false }
        bestwerte[level.name] = zuege
        speicher.set(bestwerte, forKey: "bestwerte")
        return true
    }

    func zuruecksetzen() {
        bestwerte = [:]
        speicher.removeObject(forKey: "bestwerte")
    }
}
