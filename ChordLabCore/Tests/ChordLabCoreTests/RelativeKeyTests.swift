import Testing
import ChordLabCore

@Test("Relative of a major key is the minor 9 semitones up; of a minor key, the major 3 up", arguments: PitchClass.allCases, ScaleMode.allCases)
func relativeKey(tonic: PitchClass, mode: ScaleMode) {
    let relative = Key(tonic: tonic, mode: mode).relative
    switch mode {
    case .major:
        #expect(relative == Key(tonic: tonic.transposed(by: 9), mode: .minor))
    case .minor:
        #expect(relative == Key(tonic: tonic.transposed(by: 3), mode: .major))
    }
}

@Test("Well-known relative pairs", arguments: [
    (Key(tonic: .c, mode: .major), Key(tonic: .a, mode: .minor)),
    (Key(tonic: .a, mode: .minor), Key(tonic: .c, mode: .major)),
    (Key(tonic: .g, mode: .major), Key(tonic: .e, mode: .minor)),
    (Key(tonic: .aSharp, mode: .minor), Key(tonic: .cSharp, mode: .major)),
    (Key(tonic: .b, mode: .major), Key(tonic: .gSharp, mode: .minor)),
])
func knownPairs(key: Key, expected: Key) {
    #expect(key.relative == expected)
}

@Test("Relative of the relative is the key itself", arguments: PitchClass.allCases, ScaleMode.allCases)
func relativeIsInvolution(tonic: PitchClass, mode: ScaleMode) {
    let key = Key(tonic: tonic, mode: mode)
    #expect(key.relative.relative == key)
    #expect(key.relative.mode != mode)
}

@Test("A key and its relative share chord names and spelling", arguments: PitchClass.allCases, ScaleMode.allCases)
func relativeSharesChords(tonic: PitchClass, mode: ScaleMode) {
    let key = Key(tonic: tonic, mode: mode)
    let names = key.diatonicChords.map(\.name)
    let relativeNames = key.relative.diatonicChords.map(\.name)
    #expect(Set(names) == Set(relativeNames))
    #expect(names.count == 7 && relativeNames.count == 7)
}

@Test("Flat keys keep their spelling in the relative key")
func relativeSpelling() {
    let names = Key(tonic: .cSharp, mode: .major).relative.diatonicChords.map(\.name)
    #expect(names.contains("Db"))
    #expect(names.contains("Bbm"))
    #expect(!names.contains("C#"))
}
