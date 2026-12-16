import Foundation
import Testing
import ChordLabCore

/// `x32010`: low E first, `x` muted, frets 10 and up in parentheses.
private func shape(_ fingering: GuitarFingering) -> String {
    fingering.frets.map { fret in
        guard let fret else { return "x" }
        return fret >= 10 ? "(\(fret))" : "\(fret)"
    }.joined()
}

private func chord(_ name: String, in key: Key) -> DiatonicChord {
    let all = key.diatonicChords + key.diatonicChords.flatMap { key.variants(of: $0) }
    return all.first { $0.name == name }!
}

private func shapes(_ name: String, in key: Key) -> [String] {
    chord(name, in: key).guitarFingerings.map(shape)
}

private let cMajor = Key(tonic: .c, mode: .major)
private let eMajor = Key(tonic: .e, mode: .major)
private let dMajor = Key(tonic: .d, mode: .major)
private let fSharpMajor = Key(tonic: .fSharp, mode: .major)

// Criterion 12
@Test("First fingering", arguments: [
    (cMajor, "C", "x32010"),
    (cMajor, "Dm", "xx0231"),
    (cMajor, "Em", "022000"),
    (cMajor, "F", "133211"),
    (cMajor, "G", "320003"),
    (cMajor, "Am", "x02210"),
    (cMajor, "Bdim", "x20401"),
    (cMajor, "Cmaj7", "x32000"),
    (cMajor, "G7", "320001"),
    (cMajor, "Dsus4", "xx0233"),
    (cMajor, "Asus2", "x02200"),
    (eMajor, "E", "022100"),
    (eMajor, "B", "x24442"),
    (dMajor, "D", "xx0232"),
    (dMajor, "A", "x02220"),
    (fSharpMajor, "F#", "244322"),
])
func firstFingering(key: Key, name: String, expected: String) {
    #expect(shapes(name, in: key).first == expected)
}

// Criterion 13
@Test func fullListForC() {
    #expect(shapes("C", in: cMajor) == ["x32010", "x32013", "x35553", "875558", "87558x"])
}

@Test func fullListForF() {
    #expect(shapes("F", in: cMajor) == ["133211", "10321x", "xx3565", "x87565", "x8(10)(10)(10)8"])
}

// Criterion 15
@Test func midiNotesAreOpenStringPlusFret() {
    let tuning = GuitarFingering.standardTuning
    #expect(tuning == [40, 45, 50, 55, 59, 64])
    for fingering in chord("C", in: cMajor).guitarFingerings + chord("F", in: cMajor).guitarFingerings {
        let expected = fingering.frets.enumerated().compactMap { string, fret in
            fret.map { tuning[string] + $0 }
        }
        #expect(fingering.midiNotes == expected)
    }
}

@Test func midiNotesOfOpenC() {
    #expect(chord("C", in: cMajor).guitarFingerings[0].midiNotes == [48, 52, 55, 60, 64])
}

// Criterion 14: independent property checks.
private func fingers(_ frets: [Int?]) -> Int {
    let pressed = frets.compactMap { $0 }.filter { $0 > 0 }
    let hasOpen = frets.contains(0)
    guard pressed.count > 4, !hasOpen, let low = pressed.min() else { return pressed.count }
    return pressed.filter { $0 != low }.count + 1
}

private func violations(of fingering: GuitarFingering, chord: DiatonicChord) -> [String] {
    var problems: [String] = []
    let frets = fingering.frets
    let tuning = GuitarFingering.standardTuning
    let sounding = frets.indices.filter { frets[$0] != nil }
    let pressed = frets.compactMap { $0 }.filter { $0 > 0 }
    let hasOpen = frets.contains(0)

    if frets.count != 6 { problems.append("six strings") }
    if !frets.allSatisfy({ $0 == nil || (0...12).contains($0!) }) { problems.append("1: range") }
    if sounding.count < 4 { problems.append("2: at least 4 strings") }

    let pitches = sounding.map { tuning[$0] + frets[$0]! }
    let classes = Set(pitches.map { $0 % 12 })
    if classes != Set(chord.notes.map(\.rawValue)) { problems.append("3: note set") }
    if let lowest = pitches.min(), lowest % 12 != chord.root.rawValue { problems.append("4: root in bass") }

    if let first = sounding.first, let last = sounding.last {
        let inner = (first...last).filter { frets[$0] == nil }.count
        if inner > 1 { problems.append("5: inner muted") }
    }
    if let low = pressed.min(), let high = pressed.max(), high - low > 3 { problems.append("6: span") }
    if hasOpen, (pressed.max() ?? 0) > 4 { problems.append("7: open chord above fret 4") }
    if fingers(frets) > 4 { problems.append("8: fingers") }
    if hasOpen, pressed.count > 4 { problems.append("8: too many pressed with open strings") }
    return problems
}

/// Rule 10 as a tuple: smaller is better.
private func rank(_ fingering: GuitarFingering) -> [Int] {
    let frets = fingering.frets
    let sounding = frets.indices.filter { frets[$0] != nil }
    let inner = sounding.first.map { first in (first...sounding.last!).filter { frets[$0] == nil }.count } ?? 0
    let pressed = frets.compactMap { $0 }.filter { $0 > 0 }
    let spread = (pressed.max() ?? 0) - (pressed.min() ?? 0)
    return [inner, frets.compactMap { $0 }.max() ?? 0, -sounding.count, spread, fingers(frets)]
        + frets.map { $0 ?? -1 }
}

private func isBefore(_ a: [Int], _ b: [Int]) -> Bool {
    for (x, y) in zip(a, b) where x != y { return x < y }
    return false
}

@Test("Every fingering in every key is valid and ordered", arguments: PitchClass.allCases, ScaleMode.allCases)
func fingeringsAreValid(tonic: PitchClass, mode: ScaleMode) {
    let key = Key(tonic: tonic, mode: mode)
    let chords = key.diatonicChords.flatMap { [$0] + key.variants(of: $0) }
    for chord in chords {
        let list = chord.guitarFingerings
        #expect(list.count == 5, "\(key.tonic) \(key.mode) \(chord.name): \(list.map(shape))")
        #expect(Set(list).count == list.count, "\(chord.name) has repeats")
        for fingering in list {
            let problems = violations(of: fingering, chord: chord)
            #expect(problems.isEmpty, "\(chord.name) \(shape(fingering)): \(problems)")
        }
        for (a, b) in zip(list, list.dropFirst()) {
            #expect(isBefore(rank(a), rank(b)), "\(chord.name): \(shape(a)) before \(shape(b))")
        }
        // Rule 9: no returned shape is a cut-down copy of another returned shape.
        for a in list {
            for b in list where a != b {
                let sameFrets = a.frets.indices.allSatisfy { a.frets[$0] == nil || a.frets[$0] == b.frets[$0] }
                let more = b.frets.compactMap { $0 }.count > a.frets.compactMap { $0 }.count
                #expect(!(sameFrets && more), "\(chord.name): \(shape(a)) is a part of \(shape(b))")
            }
        }
    }
}

// Criterion 16
@Test func fingeringsAreFast() {
    let chords = cMajor.diatonicChords + cMajor.diatonicChords.flatMap { cMajor.variants(of: $0) }
    var slowest = 0.0
    for chord in chords {
        // Best of three, so a busy machine (a parallel build, the simulator) does not fail the test.
        let best = (0..<3).map { _ in
            let start = Date()
            _ = chord.guitarFingerings
            return Date().timeIntervalSince(start)
        }.min()!
        slowest = max(slowest, best)
    }
    #expect(slowest <= 0.020, "slowest \(slowest * 1000) ms")
}
