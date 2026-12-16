import Testing
import Foundation
import ChordLabCore

private func centsBetween(_ a: Double, _ b: Double) -> Double {
    1200 * log2(a / b)
}

// MARK: - NoteReading

@Test("Nearest note for common frequencies", arguments: [
    (440.0, PitchClass.a, 4),
    (261.63, .c, 4),
    (82.41, .e, 2),
    (466.16, .aSharp, 4),
    (41.203, .e, 1),
])
func noteForFrequency(frequency: Double, pitchClass: PitchClass, octave: Int) throws {
    let reading = try #require(NoteReading(frequency: frequency))
    #expect(reading.pitchClass == pitchClass)
    #expect(reading.octave == octave)
    #expect(abs(reading.cents) <= 0.1)
}

@Test func concertPitchIsExactlyInTune() throws {
    let reading = try #require(NoteReading(frequency: 440))
    #expect(abs(reading.cents) < 0.001)
}

@Test("Cents off A4", arguments: [
    (445.0, 19.56),
    (435.0, -19.78),
])
func centsOffA4(frequency: Double, expected: Double) throws {
    let reading = try #require(NoteReading(frequency: frequency))
    #expect(reading.pitchClass == .a)
    #expect(reading.octave == 4)
    #expect(abs(reading.cents - expected) <= 0.05)
}

@Test func halfwayRoundsUpToNextNote() throws {
    let reading = try #require(NoteReading(frequency: 440 * pow(2, 50.0 / 1200)))
    #expect(reading.pitchClass == .aSharp)
    #expect(reading.octave == 4)
    #expect(abs(reading.cents - (-50)) <= 0.001)
}

@Test("Cents stay in -50 ..< 50", arguments: stride(from: 30.0, through: 4000.0, by: 7.3).map { $0 })
func centsRange(frequency: Double) throws {
    let reading = try #require(NoteReading(frequency: frequency))
    #expect(reading.cents >= -50)
    #expect(reading.cents < 50)
}

@Test func octaveChangesAtC() throws {
    let b3 = try #require(NoteReading(frequency: 246.94))
    #expect(b3.pitchClass == .b)
    #expect(b3.octave == 3)
    let c4 = try #require(NoteReading(frequency: 261.63))
    #expect(c4.pitchClass == .c)
    #expect(c4.octave == 4)
}

@Test func slightlyFlatCStaysC4() throws {
    let c4 = 440 * pow(2, -9.0 / 12)
    let reading = try #require(NoteReading(frequency: c4 * pow(2, -40.0 / 1200)))
    #expect(reading.pitchClass == .c)
    #expect(reading.octave == 4)
    #expect(abs(reading.cents - (-40)) <= 0.05)
}

@Test("Custom reference A4 of 432 Hz", arguments: [
    (432.0, 0.0),
    (440.0, 31.77),
])
func customReference(frequency: Double, expected: Double) throws {
    let reading = try #require(NoteReading(frequency: frequency, referenceA4: 432))
    #expect(reading.pitchClass == .a)
    #expect(reading.octave == 4)
    #expect(abs(reading.cents - expected) <= 0.05)
}

@Test("Non-positive input gives nil", arguments: [
    (0.0, 440.0),
    (-440.0, 440.0),
    (440.0, 0.0),
    (440.0, -432.0),
    (0.0, 0.0),
])
func invalidInput(frequency: Double, reference: Double) {
    #expect(NoteReading(frequency: frequency, referenceA4: reference) == nil)
}

// MARK: - PitchDetector

private let sampleRate = 44_100.0
private let sampleCount = 4096

/// Sum of sine harmonics: `amplitudes[i]` is the level of harmonic `i + 1`.
private func tone(_ frequency: Double, amplitudes: [Double] = [1]) -> [Float] {
    (0..<sampleCount).map { n in
        let t = Double(n) / sampleRate
        let sum = amplitudes.enumerated().reduce(0.0) { total, harmonic in
            total + harmonic.element * sin(2 * .pi * frequency * Double(harmonic.offset + 1) * t)
        }
        return Float(sum)
    }
}

private struct SeededGenerator: RandomNumberGenerator {
    var state: UInt64
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

@Test("Pure sine is detected within 2 cents", arguments: [41.2, 82.41, 110, 196, 440, 659.26, 987.77])
func detectsSine(frequency: Double) throws {
    let detector = PitchDetector(sampleRate: sampleRate)
    let detected = try #require(detector.frequency(of: tone(frequency)))
    #expect(abs(centsBetween(detected, frequency)) <= 2)
}

@Test func detectsFundamentalWithOvertones() throws {
    let detector = PitchDetector(sampleRate: sampleRate)
    let detected = try #require(detector.frequency(of: tone(110, amplitudes: [0.5, 1.0, 0.7])))
    #expect(abs(centsBetween(detected, 110)) <= 2)
}

@Test func silenceHasNoPitch() {
    let detector = PitchDetector(sampleRate: sampleRate)
    #expect(detector.frequency(of: [Float](repeating: 0, count: sampleCount)) == nil)
}

@Test func veryQuietSignalHasNoPitch() {
    let detector = PitchDetector(sampleRate: sampleRate)
    let quiet = tone(440).map { $0 * 0.001 }
    #expect(detector.frequency(of: quiet) == nil)
}

@Test func whiteNoiseHasNoPitch() {
    var generator = SeededGenerator(state: 42)
    let noise = (0..<sampleCount).map { _ in Float.random(in: -0.5...0.5, using: &generator) }
    let detector = PitchDetector(sampleRate: sampleRate)
    #expect(detector.frequency(of: noise) == nil)
}

@Test("Pitch above 2000 Hz has no pitch", arguments: [
    (2500.0, [1.0]),
    (3000.0, [1.0]),
    (2100.0, [0.3, 1.0, 0.6]),
])
func pitchAboveRangeIsNil(frequency: Double, amplitudes: [Double]) {
    let detector = PitchDetector(sampleRate: sampleRate)
    #expect(detector.frequency(of: tone(frequency, amplitudes: amplitudes)) == nil)
}
