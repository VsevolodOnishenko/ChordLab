/// Four chords of a key to practise, in the order they are played.
public struct Lesson: Hashable, Identifiable, Sendable {
    /// Stable id: lowercase tonic, mode and degrees, e.g. "c-major-1-5-6-4".
    public let id: String
    /// The key the chords are taken from.
    public let key: Key
    /// Scale degrees of the four chords, 1-based.
    public let degrees: [Int]
    /// Whether the lesson is available without Pro.
    public let isFree: Bool

    private init(key: Key, degrees: [Int], isFree: Bool) {
        self.key = key
        self.degrees = degrees
        self.isFree = isFree
        id = ([key.noteNames[0].lowercased(), key.mode.rawValue] + degrees.map(String.init)).joined(separator: "-")
    }

    /// The triads of the key at `degrees`.
    public var chords: [DiatonicChord] {
        let triads = key.diatonicChords
        return degrees.map { triads[$0 - 1] }
    }

    /// Single chords, then neighbouring pairs round the circle, then the whole sequence.
    public var exercises: [LessonExercise] {
        let count = degrees.count
        return (0..<count).map { .chord($0) }
            + (0..<count).map { .pair($0, ($0 + 1) % count) }
            + [.whole]
    }

    /// Built-in lessons: C major I V vi IV (free), G major I V vi IV, A minor i VI III VII.
    public static let all: [Lesson] = [
        Lesson(key: Key(tonic: .c, mode: .major), degrees: [1, 5, 6, 4], isFree: true),
        Lesson(key: Key(tonic: .g, mode: .major), degrees: [1, 5, 6, 4], isFree: false),
        Lesson(key: Key(tonic: .a, mode: .minor), degrees: [1, 6, 3, 7], isFree: false),
    ]
}

/// One practice drill of a lesson.
public enum LessonExercise: Hashable, Sendable {
    /// Drill a single chord; the value indexes `Lesson.chords`.
    case chord(Int)
    /// Drill the change from one chord to another, then back; both values index `Lesson.chords`.
    case pair(Int, Int)
    /// Play all four chords in a row without rest.
    case whole
}

/// One metronome beat of an exercise.
public enum LessonBeat: Hashable, Sendable {
    /// Strum the chord: `round` 1 or 2, `count` 1...4.
    case play(chord: Int, round: Int, count: Int)
    /// Hand on the knee; `count` 1...4; `next` is the chord to place after resting.
    case rest(count: Int, next: Int)
}

extension Lesson {
    /// One loop of the exercise, beat by beat; the screen repeats it until stopped.
    public func beats(of exercise: LessonExercise) -> [LessonBeat] {
        let range = 0..<degrees.count
        func strums(_ chord: Int) -> [LessonBeat] {
            (1...2).flatMap { round in (1...4).map { LessonBeat.play(chord: chord, round: round, count: $0) } }
        }
        func block(_ chord: Int, next: Int) -> [LessonBeat] {
            strums(chord) + (1...4).map { LessonBeat.rest(count: $0, next: next) }
        }
        switch exercise {
        case .chord(let i):
            return range.contains(i) ? block(i, next: i) : []
        case .pair(let a, let b):
            return range.contains(a) && range.contains(b) ? block(a, next: b) + block(b, next: a) : []
        case .whole:
            return range.flatMap(strums)
        }
    }
}
