import Testing
import ChordLabCore

private let cMajor = Key(tonic: .c, mode: .major)

private func chord(_ name: String, in key: Key = cMajor) throws -> DiatonicChord {
    let triads = key.diatonicChords
    let all = triads + triads.flatMap { key.variants(of: $0) }
    return try #require(all.first { $0.name == name }, "no chord \(name) in key")
}

private func progression(_ names: [String]) throws -> Progression {
    var result = Progression(key: cMajor)
    for name in names { result.append(try chord(name)) }
    return result
}

private func names(_ p: Progression) -> String {
    p.chords.map(\.name).joined(separator: " ")
}

private func described(_ suggestions: [ChordSuggestion]) -> [String] {
    suggestions.map { s in
        "\(s.chord.name) \(s.strength.map { "\($0)" } ?? "nil") \(s.mood.map { "\($0)" } ?? "nil")"
    }
}

// MARK: - replace(at:with:)

@Test func replaceChangesOnlyThatChord() throws {
    var p = try progression(["C", "G", "Am"])
    p.replace(at: 1, with: try chord("F"))
    #expect(names(p) == "C F Am")
}

@Test("Replacing the first and the last chord", arguments: [(0, "F G Am"), (2, "C G F")])
func replaceAtEdges(index: Int, expected: String) throws {
    var p = try progression(["C", "G", "Am"])
    p.replace(at: index, with: try chord("F"))
    #expect(names(p) == expected)
}

@Test func replaceWorksInFullProgression() throws {
    var p = try progression(Array(repeating: "C", count: 8))
    #expect(p.isFull)
    p.replace(at: 3, with: try chord("G"))
    #expect(p.chords.count == 8)
    #expect(names(p) == "C C C G C C C C")
}

@Test func replaceCanPutAVariant() throws {
    var p = try progression(["C", "G"])
    p.replace(at: 1, with: try chord("G7"))
    #expect(names(p) == "C G7")
}

@Test("Replace outside the range does nothing", arguments: [-1, 3, 100])
func replaceOutOfRange(index: Int) throws {
    var p = try progression(["C", "G", "Am"])
    p.replace(at: index, with: try chord("F"))
    #expect(names(p) == "C G Am")
}

@Test func replaceOnEmptyDoesNothing() throws {
    var p = Progression(key: cMajor)
    p.replace(at: 0, with: try chord("F"))
    #expect(p.chords.isEmpty)
}

// MARK: - remove(at:)

@Test("Remove shifts the rest to the left", arguments: [(0, "G Am F"), (1, "C Am F"), (2, "C G F"), (3, "C G Am")])
func removeShifts(index: Int, expected: String) throws {
    var p = try progression(["C", "G", "Am", "F"])
    p.remove(at: index)
    #expect(names(p) == expected)
}

@Test("Remove outside the range does nothing", arguments: [-1, 3, 100])
func removeOutOfRange(index: Int) throws {
    var p = try progression(["C", "G", "Am"])
    p.remove(at: index)
    #expect(names(p) == "C G Am")
}

@Test func removeOnEmptyDoesNothing() {
    var p = Progression(key: cMajor)
    p.remove(at: 0)
    #expect(p.chords.isEmpty)
}

@Test func removeFromFullProgressionFreesASlot() throws {
    var p = try progression(Array(repeating: "C", count: 8))
    p.remove(at: 2)
    #expect(p.chords.count == 7)
    #expect(!p.isFull)
    #expect(p.suggestions.count == 6)
}

@Test func removeTheOnlyChordEmptiesProgression() throws {
    var p = try progression(["C"])
    p.remove(at: 0)
    #expect(p.chords.isEmpty)
    #expect(p.suggestions.count == 7)
}

// MARK: - suggestions(at:)

@Test func suggestionsAtZeroAreAllTriadsWithoutStrengthOrMood() throws {
    let p = try progression(["C", "G", "Am"])
    let s = p.suggestions(at: 0)
    #expect(s.map(\.chord.name).joined(separator: " ") == "C Dm Em F G Am Bdim")
    #expect(s.allSatisfy { $0.strength == nil && $0.mood == nil })
}

@Test func suggestionsInTheMiddleFollowThePreviousChord() throws {
    let p = try progression(["C", "G", "Am"])
    #expect(described(p.suggestions(at: 1)) == described(try progression(["C"]).suggestions))
    #expect(described(p.suggestions(at: 2)) == described(try progression(["G"]).suggestions))
}

@Test func suggestionsInTheMiddleOfFullProgressionAreNotEmpty() throws {
    let p = try progression(Array(repeating: "C", count: 8))
    #expect(p.suggestions.isEmpty)
    #expect(described(p.suggestions(at: 4)) == described(try progression(["C"]).suggestions))
    #expect(p.suggestions(at: 0).count == 7)
}

@Test func suggestionsAtCountEqualSuggestions() throws {
    let p = try progression(["C", "G"])
    #expect(described(p.suggestions(at: 2)) == described(p.suggestions))
    let empty = Progression(key: cMajor)
    #expect(described(empty.suggestions(at: 0)) == described(empty.suggestions))
    let full = try progression(Array(repeating: "C", count: 8))
    #expect(full.suggestions(at: 8) == [])
}

@Test("Suggestions outside the range are empty", arguments: [-1, 4, 100])
func suggestionsOutOfRange(index: Int) throws {
    let p = try progression(["C", "G", "Am"])
    #expect(p.suggestions(at: index) == [])
}

@Test func suggestionsExcludeThePreviousDegree() throws {
    let p = try progression(["C", "G", "Am"])
    #expect(!p.suggestions(at: 2).map(\.chord.name).contains("G"))
}

@Test func suggestionsAtIndexAfterVariantMatchTheTriad() throws {
    let p = try progression(["G7", "C"])
    #expect(described(p.suggestions(at: 1)) == described(try progression(["G"]).suggestions))
}

@Test func chordAfterTheReplacedOneDoesNotAffectSuggestions() throws {
    let a = try progression(["C", "G", "Am"])
    let b = try progression(["C", "G", "Bdim"])
    #expect(described(a.suggestions(at: 1)) == described(b.suggestions(at: 1)))
}
