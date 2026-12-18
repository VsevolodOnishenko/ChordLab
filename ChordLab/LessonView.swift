import ChordLabCore
import SwiftUI

/// The drills of one lesson: single chords, changes between them, and the whole sequence.
struct LessonView: View {
    let lesson: Lesson

    var body: some View {
        let exercises = lesson.exercises
        List {
            section("One chord", exercises.filter { if case .chord = $0 { true } else { false } })
            section("Changes", exercises.filter { if case .pair = $0 { true } else { false } })
            section("All together", exercises.filter { $0 == .whole })
        }
        .scrollContentBackground(.hidden)
        .background(Color.studioBackground)
        .navigationTitle(lesson.chordNames)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func section(_ title: LocalizedStringKey, _ exercises: [LessonExercise]) -> some View {
        Section(title) {
            ForEach(exercises, id: \.self) { exercise in
                // A destination link: a value link here clashes with destinations declared higher on the stack.
                NavigationLink {
                    ExerciseView(lesson: lesson, exercise: exercise)
                } label: {
                    Text(verbatim: lesson.title(of: exercise))
                        .foregroundStyle(Color.studioText)
                }
                .listRowBackground(Color.studioCard)
            }
        }
    }
}

#Preview {
    NavigationStack { LessonView(lesson: Lesson.all[0]) }
}
