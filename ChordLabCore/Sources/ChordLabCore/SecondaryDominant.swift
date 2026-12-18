/// A dominant seventh chord a fifth above a chord of the key, leading to it from outside the key.
public struct SecondaryDominant: Hashable, Identifiable, Sendable {
    public var id: Int { target.degree }
    /// The triad of the key it resolves to.
    public let target: DiatonicChord
    /// Root, major third, perfect fifth, minor seventh.
    public let notes: [PitchClass]
    /// The notes spelled from the root letter a fifth above the target's letter: A C# E G, not A Db E G.
    public let noteNames: [String]

    public var root: PitchClass { notes[0] }

    /// `E7`.
    public var name: String { noteNames[0] + "7" }

    /// `V7/vi`: `V7/` and the target's `romanNumeral`.
    public var romanNumeral: String { "V7/" + target.romanNumeral }

    /// Close position from the root near middle C, the same rule as `DiatonicChord.midiNotes`.
    public var midiNotes: [Int] {
        var result = [60 + root.rawValue]
        for note in notes.dropFirst() {
            let previous = result.last!
            result.append(previous + (note.rawValue - previous % 12 + 12) % 12)
        }
        return result
    }

    /// Same search and order as `DiatonicChord.guitarFingerings`.
    public var guitarFingerings: [GuitarFingering] { DiatonicChord.fingerings(notes: notes, root: root) }
}

extension Key {
    /// In target-degree order. Skips diminished targets and dominants whose four notes all lie in the scale.
    public var secondaryDominants: [SecondaryDominant] {
        let scale = Set(scale)
        let targetLetters = noteNames.map { Self.letters.firstIndex(of: $0.first!)! }
        return diatonicChords.enumerated().compactMap { index, target in
            guard target.quality != .diminished else { return nil }
            let root = target.root.transposed(by: 7)
            let notes = [0, 4, 7, 10].map { root.transposed(by: $0) }
            guard !notes.allSatisfy(scale.contains) else { return nil }
            let letter = targetLetters[index] + 4
            let names = [0, 2, 4, 6].enumerated().map { offset, step in
                let natural = Self.naturals[(letter + step) % 7]
                let accidental = (notes[offset].rawValue - natural + 18) % 12 - 6
                return String(Self.letters[(letter + step) % 7])
                    + String(repeating: "#", count: max(accidental, 0))
                    + String(repeating: "b", count: max(-accidental, 0))
            }
            return SecondaryDominant(target: target, notes: notes, noteNames: names)
        }
    }

    private static let letters = Array("CDEFGAB")
    private static let naturals = [0, 2, 4, 5, 7, 9, 11]
}
