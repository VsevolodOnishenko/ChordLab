import ChordLabCore
import SwiftUI

/// Picks a key and shows its seven diatonic chords.
struct KeyView: View {
    @AppStorage("tonic") private var tonic = PitchClass.c
    @AppStorage("mode") private var mode = ScaleMode.major
    // Not observable: @State only keeps one player alive for the view's lifetime.
    @State private var player = ChordPlayer()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading) {
                    HStack {
                        Picker("Тоника", selection: $tonic) {
                            ForEach(PitchClass.allCases, id: \.self) { note in
                                Text(note.name)
                            }
                        }

                        Picker("Лад", selection: $mode) {
                            ForEach(ScaleMode.allCases, id: \.self) { mode in
                                Text(mode.title)
                            }
                        }
                        .pickerStyle(.segmented)
                    }

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 150))]) {
                        ForEach(Key(tonic: tonic, mode: mode).diatonicChords) { chord in
                            Button {
                                player.play(chord)
                            } label: {
                                ChordCard(chord: chord)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("\(tonic.name) \(mode.title)")
        }
    }
}

#Preview {
    KeyView()
}
