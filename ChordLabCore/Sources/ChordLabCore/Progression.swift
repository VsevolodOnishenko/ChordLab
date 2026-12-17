/// How the next chord changes the mood.
public enum ChordMood: Sendable {
    case brighter
    case darker
    /// Tension that pulls toward home.
    case tension
    /// Coming back home.
    case resolution
}

/// A triad to play next, with how well it fits and what mood it gives.
public struct ChordSuggestion: Hashable, Sendable {
    /// Always a triad.
    public let chord: DiatonicChord
    /// `nil` when the progression is empty.
    public let strength: TransitionStrength?
    /// `nil` when the progression is empty.
    public let mood: ChordMood?
}

/// Up to 8 chords of one key, with hints for what to play next.
public struct Progression: Hashable, Sendable {
    public static let maxLength = 8

    public private(set) var key: Key
    public private(set) var chords: [DiatonicChord] = []

    /// Creates an empty progression.
    public init(key: Key) {
        self.key = key
    }

    /// Whether no more chords fit.
    public var isFull: Bool { chords.count == Self.maxLength }

    /// Adds a chord at the end; does nothing when full.
    public mutating func append(_ chord: DiatonicChord) {
        guard !isFull else { return }
        chords.append(chord)
    }

    /// Removes the last chord; does nothing when empty.
    public mutating func removeLast() {
        guard !chords.isEmpty else { return }
        chords.removeLast()
    }

    /// Replaces the chord at `index`; does nothing when the index is out of range.
    public mutating func replace(at index: Int, with chord: DiatonicChord) {
        guard chords.indices.contains(index) else { return }
        chords[index] = chord
    }

    /// Removes the chord at `index` and shifts the rest left; does nothing when the index is out of range.
    public mutating func remove(at index: Int) {
        guard chords.indices.contains(index) else { return }
        chords.remove(at: index)
    }

    /// Removes all chords.
    public mutating func removeAll() {
        chords.removeAll()
    }

    /// Moves every chord to the same degree and variant in the new key.
    /// A missing variant becomes the triad.
    public mutating func changeKey(to newKey: Key) {
        let triads = newKey.diatonicChords
        chords = chords.map { chord in
            let triad = triads[chord.degree - 1]
            guard let variant = chord.variant else { return triad }
            return newKey.variants(of: triad).first { $0.variant == variant } ?? triad
        }
        key = newKey
    }

    /// Triads to play next, best fit first. Empty when the progression is full.
    public var suggestions: [ChordSuggestion] { suggestions(at: chords.count) }

    /// Triads for position `index`, judged from the chord before it. Empty when `index` is out of range or past the last slot.
    public func suggestions(at index: Int) -> [ChordSuggestion] {
        guard (0...chords.count).contains(index), index < Self.maxLength else { return [] }
        let triads = key.diatonicChords
        guard index > 0 else {
            return triads.map { ChordSuggestion(chord: $0, strength: nil, mood: nil) }
        }
        let last = chords[index - 1]
        func rank(_ strength: TransitionStrength) -> Int {
            switch strength {
            case .strong: 0
            case .possible: 1
            case .weak: 2
            }
        }
        return triads
            .filter { $0.degree != last.degree }
            .map { next in
                ChordSuggestion(chord: next, strength: last.transition(to: next), mood: Self.mood(from: last, to: next))
            }
            .sorted { a, b in
                let (ra, rb) = (rank(a.strength!), rank(b.strength!))
                return ra != rb ? ra < rb : a.chord.degree < b.chord.degree
            }
    }

    private static func mood(from last: DiatonicChord, to next: DiatonicChord) -> ChordMood {
        if next.degree == 1 && last.function == .dominant { return .resolution }
        if next.function == .dominant { return .tension }
        if next.quality == .major { return .brighter }
        return .darker
    }
}

extension Progression: Codable {
    private struct Entry: Codable {
        var degree: Int
        var variant: ChordVariant?
    }

    private enum CodingKeys: String, CodingKey {
        case key, chords
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let key = try container.decode(Key.self, forKey: .key)
        let entries = try container.decode([Entry].self, forKey: .chords)
        guard entries.count <= Self.maxLength else {
            throw DecodingError.dataCorruptedError(forKey: .chords, in: container, debugDescription: "Too many chords")
        }
        let triads = key.diatonicChords
        self.init(key: key)
        for entry in entries {
            guard (1...7).contains(entry.degree) else {
                throw DecodingError.dataCorruptedError(forKey: .chords, in: container, debugDescription: "Bad degree")
            }
            let triad = triads[entry.degree - 1]
            guard let variant = entry.variant else {
                chords.append(triad)
                continue
            }
            guard let chord = key.variants(of: triad).first(where: { $0.variant == variant }) else {
                throw DecodingError.dataCorruptedError(forKey: .chords, in: container, debugDescription: "Variant not in key")
            }
            chords.append(chord)
        }
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(key, forKey: .key)
        try container.encode(chords.map { Entry(degree: $0.degree, variant: $0.variant) }, forKey: .chords)
    }
}
