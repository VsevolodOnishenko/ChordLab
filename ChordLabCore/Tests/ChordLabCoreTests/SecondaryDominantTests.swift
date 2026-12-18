import Testing
import ChordLabCore

private let cMajor = Key(tonic: .c, mode: .major)
private let aMinor = Key(tonic: .a, mode: .minor)

private func summary(_ key: Key) -> [String] {
    key.secondaryDominants.map { "\($0.romanNumeral) \($0.name) \($0.noteNames.joined(separator: " "))" }
}

// Criterion 2
@Test func secondaryDominantsInCMajor() {
    #expect(summary(cMajor) == [
        "V7/ii A7 A C# E G",
        "V7/iii B7 B D# F# A",
        "V7/IV C7 C E G Bb",
        "V7/V D7 D F# A C",
        "V7/vi E7 E G# B D",
    ])
}

@Test func cMajorSkipsTheDominantAndTheDiminishedChord() {
    let dominants = cMajor.secondaryDominants
    #expect(!dominants.map(\.name).contains("G7"))
    #expect(!dominants.map(\.romanNumeral).contains("V7/I"))
    #expect(!dominants.map(\.romanNumeral).contains("V7/vii°"))
    #expect(dominants.map(\.target.degree) == [2, 3, 4, 5, 6])
    #expect(dominants.map(\.id) == [2, 3, 4, 5, 6])
}

// Criterion 3
@Test func secondaryDominantsInAMinor() {
    #expect(summary(aMinor) == [
        "V7/i E7 E G# B D",
        "V7/iv A7 A C# E G",
        "V7/v B7 B D# F# A",
        "V7/VI C7 C E G Bb",
        "V7/VII D7 D F# A C",
    ])
}

@Test func aMinorSkipsTheRelativeMajorAndTheDiminishedChord() {
    let dominants = aMinor.secondaryDominants
    #expect(!dominants.map(\.name).contains("G7"))
    #expect(!dominants.map(\.romanNumeral).contains("V7/III"))
    #expect(!dominants.map(\.romanNumeral).contains("V7/ii°"))
    #expect(dominants.map(\.target.degree) == [1, 4, 5, 6, 7])
}

@Test func targetIsTheKeysTriad() {
    let dominant = cMajor.secondaryDominants.last!
    #expect(dominant.target == cMajor.diatonicChords[5])
    #expect(dominant.target.name == "Am")
}

@Test func notesAreRootMajorThirdFifthMinorSeventh() {
    let dominant = cMajor.secondaryDominants.last!
    #expect(dominant.notes == [.e, .gSharp, .b, .d])
    #expect(dominant.root == .e)
}

// Criterion 4
@Test("Spelling follows the letters", arguments: [
    (Key(tonic: .f, mode: .major), "V7/ii", "D7", "D F# A C"),
    (Key(tonic: .f, mode: .major), "V7/IV", "F7", "F A C Eb"),
    (Key(tonic: .dSharp, mode: .major), "V7/vi", "G7", "G B D F"),
    (Key(tonic: .dSharp, mode: .major), "V7/ii", "C7", "C E G Bb"),
    (Key(tonic: .fSharp, mode: .major), "V7/ii", "D#7", "D# F## A# C#"),
])
func spelling(key: Key, numeral: String, name: String, notes: String) throws {
    let dominant = try #require(key.secondaryDominants.first { $0.romanNumeral == numeral })
    #expect(dominant.name == name)
    #expect(dominant.noteNames.joined(separator: " ") == notes)
}

// Criterion 5
@Test func midiNotesOfE7() throws {
    let e7 = try #require(cMajor.secondaryDominants.first { $0.name == "E7" })
    #expect(e7.midiNotes == [64, 68, 71, 74])
}

@Test func firstFingeringOfE7SoundsOnlyChordNotes() throws {
    let e7 = try #require(cMajor.secondaryDominants.first { $0.name == "E7" })
    let fingering = try #require(e7.guitarFingerings.first)
    let pitchClasses = Set(fingering.midiNotes.map { $0 % 12 })
    #expect(pitchClasses.isSubset(of: Set(e7.notes.map(\.rawValue))))
    #expect(pitchClasses.contains(PitchClass.e.rawValue))
    #expect(e7.guitarFingerings.count <= 5)
}
