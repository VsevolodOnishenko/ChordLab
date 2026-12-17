import Foundation
import Testing
import ChordLabCore

private let cMajor = Key(tonic: .c, mode: .major)
private let aMinor = Key(tonic: .a, mode: .minor)
private let dMajor = Key(tonic: .d, mode: .major)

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

private func names(_ progression: Progression) -> [String] {
    progression.chords.map(\.name)
}

private func encode(_ progression: Progression) throws -> String {
    let encoder = JSONEncoder()
    encoder.outputFormatting = .sortedKeys
    return String(decoding: try encoder.encode(progression), as: UTF8.self)
}

private func decode(_ json: String) throws -> Progression {
    try JSONDecoder().decode(Progression.self, from: Data(json.utf8))
}

private func roundTrip(_ progression: Progression) throws -> Progression {
    try decode(try encode(progression))
}

private func described(_ suggestions: [ChordSuggestion]) -> [String] {
    suggestions.map { s in
        let strength = s.strength.map { "\($0)" } ?? "nil"
        let mood = s.mood.map { "\($0)" } ?? "nil"
        return "\(s.chord.name) \(strength) \(mood)"
    }
}

// MARK: - Criteria 4-7: round trip

@Test("Round trip keeps key, chords and names", arguments: [
    (Key(tonic: .c, mode: .major), ["C", "G7", "Am", "Fadd9"]),
    (Key(tonic: .a, mode: .minor), ["Am", "Dm7", "Esus4", "G"]),
    (Key(tonic: .d, mode: .major), ["D", "A7", "Bm"]),
])
func roundTripKeepsProgression(key: Key, chordNames: [String]) throws {
    let original = try progression(chordNames, in: key)
    let restored = try roundTrip(original)
    #expect(restored == original)
    #expect(restored.key == key)
    #expect(names(restored) == chordNames)
}

@Test func roundTripOfEmptyProgression() throws {
    let original = Progression(key: aMinor)
    let restored = try roundTrip(original)
    #expect(restored == original)
    #expect(restored.key == aMinor)
    #expect(restored.chords.isEmpty)
}

// MARK: - Criterion 8

@Test func roundTripOfFullProgression() throws {
    let original = try progression(["C", "Dm7", "Em", "Fadd9", "G7", "Am", "Bdim", "Csus2"], in: cMajor)
    #expect(original.isFull)
    let restored = try roundTrip(original)
    #expect(restored == original)
    #expect(restored.isFull)
    #expect(restored.chords.count == Progression.maxLength)
}

// MARK: - Criteria 9-10: format

private let cG7Json = #"{"chords":[{"degree":1},{"degree":5,"variant":"seventh"}],"key":{"mode":"major","tonic":0}}"#

@Test func encodesToTheDocumentedFormat() throws {
    #expect(try encode(try progression(["C", "G7"], in: cMajor)) == cG7Json)
}

@Test func decodesFromTheDocumentedFormat() throws {
    let p = try decode(cG7Json)
    #expect(p.key == cMajor)
    #expect(names(p) == ["C", "G7"])
    #expect(p == (try progression(["C", "G7"], in: cMajor)))
}

// MARK: - Criterion 11: invalid data

private func chords(_ items: String) -> String {
    #"{"chords":[\#(items)],"key":{"mode":"major","tonic":0}}"#
}

@Test("Decoding rejects invalid data", arguments: [
    ("degree 0", chords(#"{"degree":0}"#)),
    ("degree 8", chords(#"{"degree":8}"#)),
    ("unknown variant", chords(#"{"degree":1,"variant":"ninth"}"#)),
    ("variant missing in key (F sus4)", chords(#"{"degree":4,"variant":"sus4"}"#)),
    ("nine chords", chords(Array(repeating: #"{"degree":1}"#, count: 9).joined(separator: ","))),
    ("tonic 12", #"{"chords":[],"key":{"mode":"major","tonic":12}}"#),
    ("tonic -1", #"{"chords":[],"key":{"mode":"major","tonic":-1}}"#),
    ("unknown mode", #"{"chords":[],"key":{"mode":"dorian","tonic":0}}"#),
])
func decodingRejectsInvalidData(_ label: String, json: String) {
    #expect(throws: (any Error).self, "\(label)") {
        try decode(json)
    }
}

@Test func decodingAcceptsEightChordsAndEdgeDegrees() throws {
    let eight = Array(repeating: #"{"degree":7}"#, count: 8).joined(separator: ",")
    let p = try decode(chords(eight))
    #expect(p.isFull)
    #expect(names(p) == Array(repeating: "Bdim", count: 8))
    #expect(try decode(chords(#"{"degree":1}"#)).chords.count == 1)
}

// MARK: - Criterion 12: decoded progression works as usual

@Test func decodedProgressionBehavesLikeBuiltOne() throws {
    let built = try progression(["C", "G"], in: cMajor)
    var decoded = try decode(try encode(built))
    #expect(described(decoded.suggestions) == described(built.suggestions))

    var builtCopy = built
    builtCopy.append(try chord("Am", in: cMajor))
    decoded.append(try chord("Am", in: cMajor))
    #expect(decoded == builtCopy)

    let g = Key(tonic: .g, mode: .major)
    decoded.changeKey(to: g)
    builtCopy.changeKey(to: g)
    #expect(decoded == builtCopy)
    #expect(names(decoded) == ["G", "D", "Em"])
}
