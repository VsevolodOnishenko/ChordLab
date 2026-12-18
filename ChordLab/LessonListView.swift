import ChordLabCore
import SwiftUI

extension Lesson {
    /// The chord names in play order: "C G Am F".
    var chordNames: String { chords.map(\.name).joined(separator: " ") }

    /// The drill's row label: "G", "G → Am" or all the chord names.
    func title(of exercise: LessonExercise) -> String {
        switch exercise {
        case .chord(let i): chords[i].name
        case .pair(let a, let b): "\(chords[a].name) → \(chords[b].name)"
        case .whole: chordNames
        }
    }
}

/// The built-in lessons; the first is free, the others need Pro.
struct LessonListView: View {
    @AppStorage("isPro") private var isPro = false
    @State private var opened: Lesson?
    @State private var showsProSheet = false

    var body: some View {
        List(Lesson.all) { lesson in
            row(lesson)
                .listRowBackground(Color.studioCard)
        }
        .scrollContentBackground(.hidden)
        .background(Color.studioBackground)
        .navigationTitle("Lessons")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(item: $opened) { LessonView(lesson: $0) }
        .sheet(isPresented: $showsProSheet) { ProSheet() }
    }

    private func row(_ lesson: Lesson) -> some View {
        let isLocked = !lesson.isFree && !isPro
        let details = "\(lesson.key.noteNames[0]) \(lesson.key.mode.title)"
        return Button {
            if isLocked { showsProSheet = true } else { opened = lesson }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: lesson.chordNames)
                        .font(.title2)
                        .bold()
                        .foregroundStyle(Color.studioText)
                    Text(verbatim: details)
                        .font(.subheadline)
                        .foregroundStyle(Color.studioSecondaryText)
                }
                Spacer()
                if isLocked {
                    Image(systemName: "lock.fill")
                        .foregroundStyle(Color.studioSecondaryText)
                        .accessibilityHidden(true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(.rect)
            .opacity(isLocked ? 0.5 : 1)
            // On the label: on the Button itself the system shows the combined inner text instead.
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(lesson.chordNames), \(details)")
            .accessibilityValue(isLocked ? Text("Pro") : Text(verbatim: ""))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack { LessonListView() }
}
