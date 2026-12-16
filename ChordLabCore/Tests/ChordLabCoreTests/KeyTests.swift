import Testing
import ChordLabCore

@Test("Chord names in a key", arguments: [
    (Key(tonic: .c, mode: .major), "C Dm Em F G Am Bdim"),
    (Key(tonic: .e, mode: .major), "E F#m G#m A B C#m D#dim"),
    (Key(tonic: .a, mode: .minor), "Am Bdim C Dm Em F G"),
    (Key(tonic: .e, mode: .minor), "Em F#dim G Am Bm C D"),
    (Key(tonic: .f, mode: .major), "F Gm Am Bb C Dm Edim"),
    (Key(tonic: .c, mode: .minor), "Cm Ddim Eb Fm Gm Ab Bb"),
    (Key(tonic: .cSharp, mode: .major), "Db Ebm Fm Gb Ab Bbm Cdim"),
    (Key(tonic: .fSharp, mode: .major), "F# G#m A#m B C# D#m E#dim"),
    (Key(tonic: .dSharp, mode: .minor), "D#m E#dim F# G#m A#m B C#"),
])
func chordNames(key: Key, expected: String) {
    #expect(key.diatonicChords.map(\.name).joined(separator: " ") == expected)
}

@Test("Roman numerals follow the mode", arguments: [
    (ScaleMode.major, "I ii iii IV V vi vii°"),
    (ScaleMode.minor, "i ii° III iv v VI VII"),
])
func romanNumerals(mode: ScaleMode, expected: String) {
    for tonic in PitchClass.allCases {
        let numerals = Key(tonic: tonic, mode: mode).diatonicChords.map(\.romanNumeral)
        #expect(numerals.joined(separator: " ") == expected, "tonic \(tonic)")
    }
}

@Test("Every key uses each letter once, with single accidentals", arguments: PitchClass.allCases, ScaleMode.allCases)
func spelling(tonic: PitchClass, mode: ScaleMode) {
    let names = Key(tonic: tonic, mode: mode).noteNames
    #expect(Set(names.map(\.first)).count == 7)
    #expect(names.allSatisfy { $0.count <= 2 })
}

@Test func chordNotesAreRootThirdFifth() {
    let chords = Key(tonic: .c, mode: .major).diatonicChords
    #expect(chords[0].notes == [.c, .e, .g])
    #expect(chords[6].notes == [.b, .d, .f])
}

@Test func midiNotesRiseFromRoot() {
    let chords = Key(tonic: .c, mode: .major).diatonicChords
    #expect(chords[0].midiNotes == [60, 64, 67])
    #expect(chords[6].midiNotes == [71, 74, 77])
}

@Test func functionsByDegree() {
    let functions = Key(tonic: .g, mode: .major).diatonicChords.map(\.function)
    #expect(functions == [.tonic, .subdominant, .tonic, .subdominant, .dominant, .tonic, .dominant])
}

@Test func transposeWrapsAround() {
    #expect(PitchClass.b.transposed(by: 1) == .c)
    #expect(PitchClass.c.transposed(by: -1) == .b)
}
