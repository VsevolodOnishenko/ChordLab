import ChordLabCore
import SwiftUI

/// Leads one drill round and round: strum 2 x 4 counts, rest 4 counts, repeat until stopped or the timer ends.
struct ExerciseView: View {
    let lesson: Lesson
    let exercise: LessonExercise

    @AppStorage("instrument") private var instrument = Instrument.piano
    @AppStorage("lessonTempo") private var tempo = 60
    @AppStorage("lessonMinutes") private var minutes = 0
    @Environment(\.scenePhase) private var scenePhase
    @ScaledMetric(relativeTo: .largeTitle) private var chordSize = 72
    @State private var playbackTask: Task<Void, Never>?
    @State private var beat: LessonBeat?
    @State private var remainingSeconds: Int?
    @State private var fingeringIndex = 0
    @State private var player = ChordPlayer()

    var body: some View {
        let chords = lesson.chords
        let index = shownChord
        let chord = chords[index]

        ScrollView {
            VStack(spacing: 24) {
                Text(verbatim: chord.name)
                    .font(.system(size: chordSize, weight: .bold))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                    .foregroundStyle(Color.studioText)

                switch instrument {
                case .piano:
                    KeyboardView(midiNotes: chord.midiNotes, noteNames: chord.noteNames)
                case .guitar:
                    FretboardView(fingerings: chord.guitarFingerings, index: fingeringIndex) { fingeringIndex = $0 }
                }

                status(chords)
                controls
            }
            .padding()
        }
        .background(Color.studioBackground)
        .navigationTitle(lesson.title(of: exercise))
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: index) { fingeringIndex = 0 }
        .onChange(of: scenePhase) { _, phase in if phase != .active { stop() } }
        .onDisappear(perform: stop)
    }

    /// The chord to put on the fingerboard: the one being played, or the next one while resting.
    private var shownChord: Int {
        switch beat ?? lesson.beats(of: exercise).first {
        case .play(let chord, _, _): chord
        case .rest(_, let next): next
        case nil: 0
        }
    }

    private func status(_ chords: [DiatonicChord]) -> some View {
        let count: Int?
        let isRest: Bool
        let value: Text
        switch beat {
        case .play(_, let round, let n):
            count = n
            isRest = false
            value = Text("Round \(round), count \(n)")
        case .rest(let n, let next):
            count = n
            isRest = true
            value = Text("Rest, count \(n), next \(chords[next].name)")
        case nil:
            count = nil
            isRest = false
            value = Text("Stopped")
        }
        return VStack(spacing: 12) {
            VStack(spacing: 4) {
                switch beat {
                case .play(_, let round, _):
                    Text(instrument == .guitar ? "Strum" : "Play")
                    Text("Round \(round) of 2").foregroundStyle(Color.studioSecondaryText)
                case .rest(_, let next):
                    Text("Hand on your knee")
                    Text("Next: \(chords[next].name)").foregroundStyle(Color.studioSecondaryText)
                case nil:
                    Text("Press Start")
                }
            }
            .font(.title3)
            .foregroundStyle(Color.studioText)
            HStack(spacing: 12) {
                ForEach(1...4, id: \.self) { n in
                    let isOn = n == count
                    Text(verbatim: "\(n)")
                        .font(.headline)
                        .foregroundStyle(isOn ? Color.studioBackground : .studioText)
                        .frame(width: 44, height: 44)
                        .background(isOn ? (isRest ? Color.studioSecondaryText : .studioAccent) : .studioCard, in: .circle)
                        .overlay { Circle().stroke(Color.studioLine, lineWidth: isOn ? 0 : 0.5) }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.studioCard, in: .rect(cornerRadius: 12))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Beat")
        .accessibilityValue(value)
    }

    private var controls: some View {
        VStack(spacing: 16) {
            Button(action: toggle) {
                Text(playbackTask == nil ? "Start" : "Stop")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .tint(.studioAccent)

            HStack {
                Text("\(tempo) BPM")
                    .monospacedDigit()
                    .foregroundStyle(Color.studioText)
                    .accessibilityHidden(true)
                Stepper("Tempo", value: $tempo, in: 40...200, step: 5)
                    .labelsHidden()
                    .accessibilityLabel("Tempo")
                    .accessibilityValue("\(tempo) BPM")
            }

            HStack {
                Picker("Timer", selection: $minutes) {
                    Text("No limit").tag(0)
                    ForEach([2, 5, 10], id: \.self) { Text("\($0) min").tag($0) }
                }
                .pickerStyle(.menu)
                .tint(.studioAccent)
                Spacer()
                if let remainingSeconds {
                    Text(verbatim: "\(remainingSeconds / 60):\(String(format: "%02d", remainingSeconds % 60))")
                        .monospacedDigit()
                        .foregroundStyle(Color.studioText)
                }
            }
        }
    }

    private func toggle() {
        if playbackTask == nil { start() } else { stop() }
    }

    /// Walks the drill's beats in a loop with a click on every beat. Tempo is re-read every beat.
    private func start() {
        let steps = lesson.beats(of: exercise)
        guard !steps.isEmpty else { return }
        let player = player
        playbackTask = Task {
            let clock = ContinuousClock()
            var deadline = clock.now
            let end = minutes > 0 ? deadline + .seconds(minutes * 60) : nil
            var index = 0
            while !Task.isCancelled {
                if let end {
                    let left = end - clock.now
                    if left <= .zero {
                        stop()
                        return
                    }
                    remainingSeconds = Int((Double(left.components.seconds) + Double(left.components.attoseconds) / 1e18).rounded(.up))
                }
                let step = steps[index % steps.count]
                beat = step
                switch step {
                case .play(_, _, let count), .rest(let count, _):
                    player.click(accent: count == 1)
                }
                deadline += .seconds(60.0 / Double(tempo))
                try? await clock.sleep(until: deadline)
                index += 1
            }
        }
    }

    private func stop() {
        playbackTask?.cancel()
        playbackTask = nil
        beat = nil
        remainingSeconds = nil
    }
}

#Preview {
    NavigationStack { ExerciseView(lesson: Lesson.all[0], exercise: .chord(0)) }
}
