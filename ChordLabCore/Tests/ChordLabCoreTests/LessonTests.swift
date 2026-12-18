import Testing
import ChordLabCore

/// Helpers that spell out one block of beats, so the expected arrays read like the rules.
private func strums(chord: Int, round: Int) -> [LessonBeat] {
    (1...4).map { LessonBeat.play(chord: chord, round: round, count: $0) }
}

private func rests(next: Int) -> [LessonBeat] {
    (1...4).map { LessonBeat.rest(count: $0, next: next) }
}

/// One chord block: two rounds of strums, then a rest that places `next`.
private func block(chord: Int, next: Int) -> [LessonBeat] {
    strums(chord: chord, round: 1) + strums(chord: chord, round: 2) + rests(next: next)
}

@Test func builtInLessonsHaveIdsKeysAndFreeFlags() {
    let lessons = Lesson.all
    #expect(lessons.map(\.id) == ["c-major-1-5-6-4", "g-major-1-5-6-4", "a-minor-1-6-3-7"])
    #expect(lessons.map(\.key) == [Key(tonic: .c, mode: .major), Key(tonic: .g, mode: .major), Key(tonic: .a, mode: .minor)])
    #expect(lessons.map(\.isFree) == [true, false, false])
}

@Test("Chord names of built-in lessons", arguments: [
    (0, "C G Am F"),
    (1, "G D Em C"),
    (2, "Am F C G"),
])
func lessonChordNames(index: Int, expected: String) {
    #expect(Lesson.all[index].chords.map(\.name).joined(separator: " ") == expected)
}

@Test func lessonHasNineExercisesInOrder() {
    let exercises = Lesson.all[0].exercises
    #expect(exercises.count == 9)
    let expected: [LessonExercise] = [
        .chord(0), .chord(1), .chord(2), .chord(3),
        .pair(0, 1), .pair(1, 2), .pair(2, 3), .pair(3, 0),
        .whole,
    ]
    #expect(exercises == expected)
}

@Test func singleChordLoopBeats() {
    let beats = Lesson.all[0].beats(of: .chord(1))
    #expect(beats.count == 12)
    #expect(beats == block(chord: 1, next: 1))
}

@Test func pairLoopGoesThereAndBack() {
    let beats = Lesson.all[0].beats(of: .pair(0, 1))
    #expect(beats.count == 24)
    // After the first chord the rest hands over to the second, and back again after the second.
    #expect(beats == block(chord: 0, next: 1) + block(chord: 1, next: 0))
}

@Test func wholeLoopPlaysEveryChordWithoutRest() {
    let beats = Lesson.all[0].beats(of: .whole)
    #expect(beats.count == 32)
    #expect(beats.allSatisfy { if case .play = $0 { true } else { false } })
    let expected = (0..<4).flatMap { strums(chord: $0, round: 1) + strums(chord: $0, round: 2) }
    #expect(beats == expected)
}

@Test("Indices out of range give no beats", arguments: [
    LessonExercise.chord(4),
    .chord(-1),
    .pair(0, 4),
    .pair(4, 0),
])
func outOfRangeExerciseIsEmpty(exercise: LessonExercise) {
    #expect(Lesson.all[0].beats(of: exercise).isEmpty)
}
