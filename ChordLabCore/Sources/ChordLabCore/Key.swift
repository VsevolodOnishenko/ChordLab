/// One of the 12 pitch classes, counted in semitones from C.
public enum PitchClass: Int, CaseIterable, Sendable {
    case c, cSharp, d, dSharp, e, f, fSharp, g, gSharp, a, aSharp, b

    /// The pitch class the given number of semitones above this one.
    public func transposed(by semitones: Int) -> PitchClass {
        PitchClass(rawValue: (rawValue + semitones % 12 + 12) % 12)!
    }
}

/// Major or natural minor.
public enum ScaleMode: String, CaseIterable, Sendable {
    case major, minor

    /// Semitone steps between neighbouring scale notes.
    var steps: [Int] {
        switch self {
        case .major: [2, 2, 1, 2, 2, 2, 1]
        case .minor: [2, 1, 2, 2, 1, 2, 2]
        }
    }
}

/// The role a chord plays in a key: home, walk away, or tension.
public enum HarmonicFunction: Sendable {
    case tonic, subdominant, dominant
}

/// How naturally one chord leads to the next.
public enum TransitionStrength: Sendable {
    /// Moves along home → walk → tension → home, or leaves home either way.
    case strong
    /// Works, but steps back: walk → home or tension → walk.
    case possible
    /// Stays in the same role, so nothing moves.
    case weak
}

/// The quality of a triad.
public enum ChordQuality: Sendable {
    case major, minor, diminished
}

/// A tonic and a mode, such as E minor.
public struct Key: Hashable, Sendable {
    public var tonic: PitchClass
    public var mode: ScaleMode

    /// Creates a key from its tonic and mode.
    public init(tonic: PitchClass, mode: ScaleMode) {
        self.tonic = tonic
        self.mode = mode
    }

    /// The key with the same notes and chords: C major ↔ A minor.
    public var relative: Key {
        switch mode {
        case .major: Key(tonic: tonic.transposed(by: 9), mode: .minor)
        case .minor: Key(tonic: tonic.transposed(by: 3), mode: .major)
        }
    }

    /// The seven notes of the scale, starting from the tonic.
    public var scale: [PitchClass] {
        var notes = [tonic]
        for step in mode.steps.dropLast() {
            notes.append(notes.last!.transposed(by: step))
        }
        return notes
    }

    /// The scale spelled with each letter A–G once, such as `F G A Bb C D E`.
    ///
    /// Of the possible tonic spellings, the one with fewer accidentals wins;
    /// a tie goes to sharps, so the keys are F# major and D# minor.
    public var noteNames: [String] {
        let naturals = [0, 2, 4, 5, 7, 9, 11] // C D E F G A B
        let scale = scale
        // For each tonic letter: (letter, accidental) per note; accidental -1 is a flat, +1 a sharp.
        let spellings = (0..<7).map { tonicLetter in
            scale.enumerated().map { index, note in
                let letter = (tonicLetter + index) % 7
                return (letter: letter, accidental: (note.rawValue - naturals[letter] + 18) % 12 - 6)
            }
        }
        .filter { abs($0[0].accidental) <= 1 }
        let best = spellings.min { a, b in
            let (countA, countB) = (a.map { abs($0.accidental) }.reduce(0, +), b.map { abs($0.accidental) }.reduce(0, +))
            return countA != countB ? countA < countB : a[0].accidental > b[0].accidental
        }!
        return best.map { letter, accidental in
            ["C", "D", "E", "F", "G", "A", "B"][letter]
                + String(repeating: "#", count: max(accidental, 0))
                + String(repeating: "b", count: max(-accidental, 0))
        }
    }

    /// The seven triads built on the scale notes, in degree order.
    public var diatonicChords: [DiatonicChord] {
        let scale = scale
        let names = noteNames
        return (0..<7).map { index in
            let root = scale[index]
            let third = scale[(index + 2) % 7]
            let fifth = scale[(index + 4) % 7]
            let quality: ChordQuality = switch (semitones(from: root, to: third), semitones(from: root, to: fifth)) {
            case (4, _): .major
            case (3, 7): .minor
            default: .diminished
            }
            return DiatonicChord(
                degree: index + 1,
                notes: [root, third, fifth],
                noteNames: [names[index], names[(index + 2) % 7], names[(index + 4) % 7]],
                quality: quality
            )
        }
    }

    private func semitones(from low: PitchClass, to high: PitchClass) -> Int {
        (high.rawValue - low.rawValue + 12) % 12
    }
}

/// A triad on one degree of a key.
public struct DiatonicChord: Hashable, Identifiable, Sendable {
    public var id: Int { degree }

    /// The scale degree, from 1 to 7.
    public let degree: Int
    /// Root, third and fifth.
    public let notes: [PitchClass]
    /// Root, third and fifth, spelled as in the key.
    public let noteNames: [String]
    public let quality: ChordQuality

    /// The root note.
    public var root: PitchClass { notes[0] }

    /// MIDI note numbers in close position, with the root in the octave of middle C (60).
    public var midiNotes: [Int] {
        var result = [60 + root.rawValue]
        for note in notes.dropFirst() {
            let previous = result.last!
            result.append(previous + (note.rawValue - previous % 12 + 12) % 12)
        }
        return result
    }

    /// The chord symbol, such as `F#m` or `Bb`.
    public var name: String {
        switch quality {
        case .major: noteNames[0]
        case .minor: noteNames[0] + "m"
        case .diminished: noteNames[0] + "dim"
        }
    }

    /// The degree in Roman numerals: upper case for major, lower case for minor, `°` for diminished.
    public var romanNumeral: String {
        let numeral = ["I", "II", "III", "IV", "V", "VI", "VII"][degree - 1]
        switch quality {
        case .major: return numeral
        case .minor: return numeral.lowercased()
        case .diminished: return numeral.lowercased() + "°"
        }
    }

    /// The chord's role, by degree: I, iii, vi are home; ii, IV walk away; V, vii° build tension.
    public var function: HarmonicFunction {
        switch degree {
        case 1, 3, 6: .tonic
        case 2, 4: .subdominant
        default: .dominant
        }
    }

    /// How naturally this chord leads to `next`, judged by their roles.
    public func transition(to next: DiatonicChord) -> TransitionStrength {
        switch (function, next.function) {
        case (.tonic, .subdominant), (.tonic, .dominant), (.subdominant, .dominant), (.dominant, .tonic): .strong
        case (.subdominant, .tonic), (.dominant, .subdominant): .possible
        default: .weak
        }
    }
}
