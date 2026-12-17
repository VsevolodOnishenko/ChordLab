import ChordLabCore
import Foundation
import Observation

/// A progression the user saved under a name.
struct SavedProgression: Codable, Identifiable {
    var id = UUID()
    var name: String
    var date = Date()
    var progression: Progression

    /// Chord names separated by spaces, e.g. "C G Am F".
    var chordNames: String { progression.chords.map(\.name).joined(separator: " ") }
}

/// Reads and writes progressions in `UserDefaults` as JSON; unreadable data counts as empty.
enum ProgressionStorage {
    static let listKey = "savedProgressions"
    static let currentKey = "currentProgression"

    static func resetIfRequested() {
        guard UserDefaults.standard.bool(forKey: "resetProgressions") else { return }
        UserDefaults.standard.removeObject(forKey: listKey)
        UserDefaults.standard.removeObject(forKey: currentKey)
    }

    static func load<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    static func save(_ value: some Encodable, key: String) {
        UserDefaults.standard.set(try? JSONEncoder().encode(value), forKey: key)
    }
}

/// The saved list, newest first; writes itself on every change.
@Observable
final class SavedProgressions {
    var items: [SavedProgression] = ProgressionStorage.load([SavedProgression].self, key: ProgressionStorage.listKey) ?? [] {
        didSet { ProgressionStorage.save(items, key: ProgressionStorage.listKey) }
    }
}
