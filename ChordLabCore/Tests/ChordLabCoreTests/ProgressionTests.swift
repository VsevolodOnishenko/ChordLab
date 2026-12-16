import Testing
import ChordLabCore

private let cMajor = Key(tonic: .c, mode: .major)
private let aMinor = Key(tonic: .a, mode: .minor)

/// Finds a chord by name among the key's triads and their variants.
private func chord(_ name: String, in key: Key) throws -> DiatonicChord {
    let triads = key.diatonicChords
    let all = triads + triads.flatMap { key.variants(of: $0) }
    return try #require(all.first { $0.name == name }, "no chord \(name) in key")
}

private func progression(_ names: [String], in key: Key) throws -> Progression {
    var result = Progression(key: key)
    for name in names { result.append(try chord(name, in: key)) }
    return result
}

/// "Dm strong darker" for each suggestion, in order.
private func described(_ suggestions: [ChordSuggestion]) -> [String] {
    suggestions.map { s in
        let strength = s.strength.map { "\($0)" } ?? "nil"
        let mood = s.mood.map { "\($0)" } ?? "nil"
        return "\(s.chord.name) \(strength) \(mood)"
    }
}

private func names(_ progression: Progression) -> [String] {
    progression.chords.map(\.name)
}

// MARK: - Criterion 5

@Test func suggestionsAfterTonicInCMajor() throws {
    let p = try progression(["C"], in: cMajor)
    #expect(described(p.suggestions) == [
        "Dm strong darker",
        "F strong brighter",
        "G strong tension",
        "Bdim strong tension",
        "Em weak darker",
        "Am weak darker",
    ])
}

// MARK: - Criterion 6

@Test func suggestionsAfterDominantInCMajor() throws {
    let p = try progression(["G"], in: cMajor)
    #expect(described(p.suggestions) == [
        "C strong resolution",
        "Em strong darker",
        "Am strong darker",
        "Dm possible darker",
        "F possible brighter",
        "Bdim weak tension",
    ])
}

// MARK: - Criterion 7

@Test func suggestionsAfterTonicInAMinor() throws {
    let p = try progression(["Am"], in: aMinor)
    #expect(described(p.suggestions) == [
        "Bdim strong darker",
        "Dm strong darker",
        "Em strong tension",
        "G strong tension",
        "C weak brighter",
        "F weak brighter",
    ])
}

// MARK: - Criterion 8

@Test func suggestionsAfterVariantMatchTheTriad() throws {
    let afterG7 = try progression(["G7"], in: cMajor)
    let afterG = try progression(["G"], in: cMajor)
    #expect(try chord("G7", in: cMajor).variant == .seventh)
    #expect(described(afterG7.suggestions) == described(afterG.suggestions))
}

@Test func suggestionsAreAlwaysTriads() throws {
    let p = try progression(["Cmaj7"], in: cMajor)
    #expect(p.suggestions.count == 6)
    #expect(p.suggestions.allSatisfy { $0.chord.variant == nil })
}

// MARK: - Criterion 9

@Test func emptyProgressionSuggestsAllChordsWithoutStrengthOrMood() {
    let p = Progression(key: cMajor)
    #expect(p.chords.isEmpty)
    #expect(p.suggestions.map(\.chord.name).joined(separator: " ") == "C Dm Em F G Am Bdim")
    #expect(p.suggestions.allSatisfy { $0.strength == nil && $0.mood == nil })
}

// MARK: - Criterion 10

@Test func progressionStopsAtSixteenChords() throws {
    let c = try chord("C", in: cMajor)
    let g = try chord("G", in: cMajor)
    var p = Progression(key: cMajor)
    for _ in 0..<15 { p.append(c) }
    #expect(!p.isFull)
    #expect(!p.suggestions.isEmpty)

    p.append(c)
    #expect(p.chords.count == Progression.maxLength)
    #expect(p.isFull)
    #expect(p.suggestions == [])

    p.append(g)
    #expect(p.chords.count == 16)
    #expect(p.chords.allSatisfy { $0.name == "C" })
}

@Test func removingFromFullProgressionFreesASlot() throws {
    let c = try chord("C", in: cMajor)
    var p = Progression(key: cMajor)
    for _ in 0..<16 { p.append(c) }
    p.removeLast()
    #expect(!p.isFull)
    #expect(p.suggestions.count == 6)
}

// MARK: - Criterion 1 (rule), repeats and variants

@Test func appendKeepsVariantsAndAllowsRepeats() throws {
    let p = try progression(["Cmaj7", "Cmaj7", "C"], in: cMajor)
    #expect(names(p) == ["Cmaj7", "Cmaj7", "C"])
}

// MARK: - Criterion 11

@Test func removeLastOnEmptyDoesNothing() {
    var p = Progression(key: cMajor)
    p.removeLast()
    #expect(p.chords.isEmpty)
    #expect(p.suggestions.count == 7)
}

@Test func removeLastDropsOnlyTheLastChord() throws {
    var p = try progression(["C", "G", "Am"], in: cMajor)
    p.removeLast()
    #expect(names(p) == ["C", "G"])
}

@Test func removeAllClears() throws {
    var p = try progression(["C", "G", "Am"], in: cMajor)
    p.removeAll()
    #expect(p.chords.isEmpty)
    #expect(p.suggestions.count == 7)
    p.removeAll()
    #expect(p.chords.isEmpty)
}

// MARK: - Criterion 12

@Test("Changing key keeps degrees and variants", arguments: [
    (Key(tonic: .g, mode: .major), "G D7 Em Cadd9"),
    (Key(tonic: .a, mode: .minor), "Am Em7 F Dmadd9"),
])
func changeKeyKeepsDegreesAndVariants(newKey: Key, expected: String) throws {
    var p = try progression(["C", "G7", "Am", "Fadd9"], in: cMajor)
    p.changeKey(to: newKey)
    #expect(p.key == newKey)
    #expect(names(p).joined(separator: " ") == expected)
}

@Test func changeKeyFallsBackToTriadWhenVariantIsMissing() throws {
    var p = try progression(["Dsus4"], in: aMinor)
    p.changeKey(to: cMajor)
    #expect(names(p) == ["F"])
    #expect(p.chords[0].variant == nil)
}

@Test func changeKeyOnEmptyProgressionOnlyChangesKey() {
    var p = Progression(key: cMajor)
    p.changeKey(to: aMinor)
    #expect(p.key == aMinor)
    #expect(p.chords.isEmpty)
    #expect(p.suggestions.map(\.chord.name).joined(separator: " ") == "Am Bdim C Dm Em F G")
}

@Test func suggestionsFollowTheNewKey() throws {
    var p = try progression(["C", "G"], in: cMajor)
    p.changeKey(to: Key(tonic: .g, mode: .major))
    #expect(described(p.suggestions) == described(try progression(["G", "D"], in: Key(tonic: .g, mode: .major)).suggestions))
}
