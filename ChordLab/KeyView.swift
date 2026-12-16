import ChordLabCore
import SwiftUI

/// Picks a key and shows its seven diatonic chords.
struct KeyView: View {
    @AppStorage("tonic") private var tonic = PitchClass.c
    @AppStorage("mode") private var mode = ScaleMode.major
    @AppStorage("playsChordOnTap") private var playsChordOnTap = true
    // Not observable: @State only keeps one player alive for the view's lifetime.
    @State private var player = ChordPlayer()
    /// The degree, not the chord, so switching keys keeps the same step selected.
    @State private var selectedDegree: Int?

    var body: some View {
        let key = Key(tonic: tonic, mode: mode)
        let chords = key.diatonicChords
        let selected = chords.first { $0.degree == selectedDegree }
        let title = "\(key.noteNames[0]) \(mode.title)"
        let relativeTitle = "\(key.relative.noteNames[0]) \(key.relative.mode.title)"

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading) {
                    HStack {
                        Picker("Tonic note", selection: $tonic) {
                            ForEach(PitchClass.allCases, id: \.self) { note in
                                // The tonic as this mode spells it: Db major, but C# minor.
                                Text(Key(tonic: note, mode: mode).noteNames[0])
                            }
                        }

                        Picker("Mode", selection: $mode) {
                            ForEach(ScaleMode.allCases, id: \.self) { mode in
                                Text(mode.title)
                            }
                        }
                        .pickerStyle(.segmented)
                    }

                    KeyboardView(chord: selected)

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 150))]) {
                        ForEach(chords) { chord in
                            Button {
                                select(chord)
                            } label: {
                                ChordCard(
                                    chord: chord,
                                    isSelected: chord == selected,
                                    transition: chord == selected ? nil : selected?.transition(to: chord)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding()
            }
            .background(Color.studioBackground)
            .navigationTitle(title)
            .toolbar {
                let relative = key.relative
                Button(relativeTitle) {
                    // Both keys share chords, so keep the same chord selected, found by name.
                    let name = selected?.name
                    tonic = relative.tonic
                    mode = relative.mode
                    selectedDegree = relative.diatonicChords.first { $0.name == name }?.degree
                }
            }
        }
    }

    private func select(_ chord: DiatonicChord) {
        selectedDegree = chord.degree
        if playsChordOnTap { player.play(chord) }
    }
}

#Preview {
    KeyView()
}
