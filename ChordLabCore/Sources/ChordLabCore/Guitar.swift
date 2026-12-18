import Foundation

/// One way to play a chord on a guitar in standard tuning.
public struct GuitarFingering: Hashable, Sendable {
    /// MIDI notes of the open strings, low E to high E: E2 A2 D3 G3 B3 E4.
    public static let standardTuning = [40, 45, 50, 55, 59, 64]

    /// Fret per string, low E first: `nil` is muted, 0 is open.
    public let frets: [Int?]

    /// Sounding notes, low to high.
    public var midiNotes: [Int] {
        frets.enumerated().compactMap { string, fret in
            fret.map { Self.standardTuning[string] + $0 }
        }
    }
}

extension DiatonicChord {
    /// Up to five fingerings, the easiest first.
    public var guitarFingerings: [GuitarFingering] { Self.fingerings(notes: notes, root: root) }

    /// The search behind `guitarFingerings`, shared with other chord types.
    static func fingerings(notes: [PitchClass], root: PitchClass) -> [GuitarFingering] {
        let tuning = GuitarFingering.standardTuning
        let wanted = Set(notes.map(\.rawValue))
        let rootClass = root.rawValue

        // Per string: muted, or a fret whose note is in the chord.
        let options: [[Int?]] = tuning.map { open in
            [nil] + (0...12).filter { wanted.contains((open + $0) % 12) }.map { Optional($0) }
        }

        var valid: [[Int?]] = []
        var current = [Int?](repeating: nil, count: 6)

        func search(_ string: Int, low: Int, high: Int, inner: Int, pending: Int, started: Bool, open: Bool) {
            if string == 6 {
                if isValid(current) { valid.append(current) }
                return
            }
            for option in options[string] {
                var newLow = low, newHigh = high, newInner = inner, newPending = pending
                var newOpen = open
                if let fret = option {
                    if fret > 0 {
                        newLow = min(low, fret)
                        newHigh = max(high, fret)
                        if newHigh - newLow > 3 { continue }
                    } else {
                        newOpen = true
                    }
                    if newOpen, newHigh > 4 { continue }
                    if started { newInner += pending }
                    if newInner > 1 { continue }
                    newPending = 0
                } else if started {
                    newPending += 1
                }
                current[string] = option
                search(string + 1, low: newLow, high: newHigh, inner: newInner, pending: newPending,
                       started: started || option != nil, open: newOpen)
            }
            current[string] = nil
        }

        func isValid(_ frets: [Int?]) -> Bool {
            let sounding = frets.indices.filter { frets[$0] != nil }
            guard sounding.count >= 4, let first = sounding.first, let last = sounding.last else { return false }
            guard (last - first + 1) - sounding.count <= 1 else { return false }
            let pitches = sounding.map { tuning[$0] + frets[$0]! }
            guard Set(pitches.map { $0 % 12 }) == wanted, pitches.min()! % 12 == rootClass else { return false }
            let pressed = frets.compactMap { $0 }.filter { $0 > 0 }
            if frets.contains(0), (pressed.max() ?? 0) > 4 { return false }
            return Self.fingerCount(frets) <= 4
        }

        search(0, low: .max, high: .min, inner: 0, pending: 0, started: false, open: false)

        // Rule 9: drop shapes that are a cut-down copy of another valid shape.
        // A shape is a code in base 14 (13 is muted), so copies are found by integer lookup.
        func code(_ frets: [Int?]) -> Int { frets.reduce(0) { $0 * 14 + ($1 ?? 13) } }
        let powers = (0..<6).map { Int(pow(14.0, Double(5 - $0))) }
        let validCodes = Set(valid.map(code))
        var dominated = Set<Int>()
        for shape in valid {
            let sounding = shape.indices.filter { shape[$0] != nil }
            let full = code(shape)
            for mask in 1..<(1 << sounding.count) - 1 where mask.nonzeroBitCount >= 4 {
                var part = full
                for (bit, string) in sounding.enumerated() where mask & (1 << bit) == 0 {
                    part += (13 - shape[string]!) * powers[string]
                }
                if validCodes.contains(part) { dominated.insert(part) }
            }
        }

        let ranked = valid.filter { !dominated.contains(code($0)) }
            .map { (rank: Self.rank($0), frets: $0) }
            .sorted { $0.rank.lexicographicallyPrecedes($1.rank) }
        return ranked.prefix(5).map { GuitarFingering(frets: $0.frets) }
    }

    private static func fingerCount(_ frets: [Int?]) -> Int {
        let pressed = frets.compactMap { $0 }.filter { $0 > 0 }
        guard pressed.count > 4, !frets.contains(0), let low = pressed.min() else { return pressed.count }
        return pressed.filter { $0 != low }.count + 1
    }

    /// Rule 10 as a sort key: smaller is easier.
    private static func rank(_ frets: [Int?]) -> [Int] {
        let sounding = frets.indices.filter { frets[$0] != nil }
        let inner = (sounding.last! - sounding.first! + 1) - sounding.count
        let pressed = frets.compactMap { $0 }.filter { $0 > 0 }
        let spread = (pressed.max() ?? 0) - (pressed.min() ?? 0)
        return [inner, frets.compactMap { $0 }.max() ?? 0, -sounding.count, spread, fingerCount(frets)]
            + frets.map { $0 ?? -1 }
    }
}
