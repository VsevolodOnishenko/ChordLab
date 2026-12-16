import Testing
import ChordLabCore

private func variantNames(_ key: Key) -> [String] {
    key.diatonicChords.map { key.variants(of: $0).map(\.name).joined(separator: " ") }
}

// Criterion 1
@Test func variantsInEMinor() {
    #expect(variantNames(Key(tonic: .e, mode: .minor)) == [
        "Em7 Esus2 Esus4 E7sus4 Emadd9",
        "F#m7b5",
        "Gmaj7 Gsus2 Gsus4 Gadd9",
        "Am7 Asus2 Asus4 A7sus4 Amadd9",
        "Bm7 Bsus4 B7sus4",
        "Cmaj7 Csus2 Cadd9",
        "D7 Dsus2 Dsus4 D7sus4 Dadd9",
    ])
}

@Test func variantsInCMajor() {
    #expect(variantNames(Key(tonic: .c, mode: .major)) == [
        "Cmaj7 Csus2 Csus4 Cadd9",
        "Dm7 Dsus2 Dsus4 D7sus4 Dmadd9",
        "Em7 Esus4 E7sus4",
        "Fmaj7 Fsus2 Fadd9",
        "G7 Gsus2 Gsus4 G7sus4 Gadd9",
        "Am7 Asus2 Asus4 A7sus4 Amadd9",
        "Bm7b5",
    ])
}

@Test("Every variant lies entirely in the key", arguments: PitchClass.allCases, ScaleMode.allCases)
func variantsStayInKey(tonic: PitchClass, mode: ScaleMode) {
    let key = Key(tonic: tonic, mode: mode)
    for chord in key.diatonicChords {
        let variants = key.variants(of: chord)
        #expect(!variants.isEmpty, "degree \(chord.degree)")
        if chord.quality == .diminished {
            #expect(variants.map(\.suffix) == ["m7b5"])
        }
        for variant in variants {
            #expect(variant.notes.allSatisfy { key.scale.contains($0) }, "\(variant.name) in \(key)")
            #expect(variant.notes[0] == chord.root)
        }
    }
}

// Criterion 2
@Test func variantNotesAreSpelledByKey() {
    let fMajor = Key(tonic: .f, mode: .major)
    let chords = fMajor.diatonicChords
    let first = fMajor.variants(of: chords[0])[0]
    #expect(first.name == "Fmaj7")
    #expect(first.noteNames == ["F", "A", "C", "E"])
    let fourth = fMajor.variants(of: chords[3])[0]
    #expect(fourth.name == "Bbmaj7")
    #expect(fourth.noteNames == ["Bb", "D", "F", "A"])

    let cMinor = Key(tonic: .c, mode: .minor)
    let seventh = cMinor.variants(of: cMinor.diatonicChords[6])[0]
    #expect(seventh.name == "Bb7")
    #expect(seventh.noteNames == ["Bb", "D", "F", "Ab"])
}

@Test func variantNotesAndNamesMatch() {
    let key = Key(tonic: .c, mode: .major)
    let g = key.diatonicChords[4]
    let byName = Dictionary(uniqueKeysWithValues: key.variants(of: g).map { ($0.name, $0) })
    #expect(byName["G7"]?.noteNames == ["G", "B", "D", "F"])
    #expect(byName["G7"]?.notes == [.g, .b, .d, .f])
    #expect(byName["Gsus2"]?.noteNames == ["G", "A", "D"])
    #expect(byName["Gsus4"]?.noteNames == ["G", "C", "D"])
    #expect(byName["G7sus4"]?.noteNames == ["G", "C", "D", "F"])
    #expect(byName["Gadd9"]?.noteNames == ["G", "B", "D", "A"])
}

// Criterion 3
@Test func variantMidiNotesAreClose() {
    let key = Key(tonic: .c, mode: .major)
    let midi = Dictionary(uniqueKeysWithValues: key.variants(of: key.diatonicChords[4]).map { ($0.name, $0.midiNotes) })
    #expect(midi["G7"] == [67, 71, 74, 77])
    #expect(midi["Gsus2"] == [67, 69, 74])
    #expect(midi["Gsus4"] == [67, 72, 74])
    #expect(midi["G7sus4"] == [67, 72, 74, 77])
    #expect(midi["Gadd9"] == [67, 71, 74, 81])
}

@Test("MIDI notes rise from the root and stay within 85", arguments: PitchClass.allCases, ScaleMode.allCases)
func variantMidiRange(tonic: PitchClass, mode: ScaleMode) {
    let key = Key(tonic: tonic, mode: mode)
    for chord in key.diatonicChords {
        for variant in key.variants(of: chord) {
            let midi = variant.midiNotes
            #expect(midi.count == variant.notes.count, "\(variant.name)")
            #expect(midi[0] == 60 + chord.root.rawValue, "\(variant.name)")
            #expect(zip(midi, midi.dropFirst()).allSatisfy { $0 < $1 }, "\(variant.name) \(midi)")
            #expect(zip(midi, variant.notes).allSatisfy { $0 % 12 == $1.rawValue }, "\(variant.name) \(midi)")
            #expect(midi.max()! <= 85, "\(variant.name) in \(key): \(midi)")
        }
    }
}

// Criterion 4
@Test("A variant keeps its triad's role", arguments: PitchClass.allCases, ScaleMode.allCases)
func variantKeepsRole(tonic: PitchClass, mode: ScaleMode) {
    let key = Key(tonic: tonic, mode: mode)
    let triads = key.diatonicChords
    for triad in triads {
        let target = triads.first { $0.degree != triad.degree }!
        for variant in key.variants(of: triad) {
            #expect(variant.degree == triad.degree)
            #expect(variant.romanNumeral == triad.romanNumeral)
            #expect(variant.function == triad.function)
            #expect(variant.transition(to: target) == triad.transition(to: target))
        }
    }
}

@Test func triadsAreUnchanged() {
    let triads = Key(tonic: .c, mode: .major).diatonicChords
    #expect(triads.allSatisfy { $0.variant == nil })
    #expect(triads.map(\.suffix) == ["", "m", "m", "", "", "m", "dim"])
    #expect(triads.map(\.notes.count) == [3, 3, 3, 3, 3, 3, 3])
}

// Criterion 5
@Test func suffixBuildsName() {
    for key in [Key(tonic: .c, mode: .major), Key(tonic: .fSharp, mode: .minor), Key(tonic: .cSharp, mode: .major)] {
        for triad in key.diatonicChords {
            for chord in [triad] + key.variants(of: triad) {
                #expect(chord.name == chord.noteNames[0] + chord.suffix)
            }
        }
    }
}

@Test func variantKindsAndSuffixes() {
    let key = Key(tonic: .e, mode: .minor)
    let tonic = key.variants(of: key.diatonicChords[0])
    #expect(tonic.map(\.variant) == [.seventh, .sus2, .sus4, .seventhSus4, .add9])
    #expect(tonic.map(\.suffix) == ["m7", "sus2", "sus4", "7sus4", "madd9"])
    let third = key.variants(of: key.diatonicChords[2])
    #expect(third.map(\.suffix) == ["maj7", "sus2", "sus4", "add9"])
}
