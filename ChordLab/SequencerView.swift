import ChordLabCore
import SwiftUI

/// Builds a progression of up to 16 chords, with hints for what to play next.
struct SequencerView: View {
    @AppStorage("tonic") private var tonic = PitchClass.c
    @AppStorage("mode") private var mode = ScaleMode.major
    @AppStorage("instrument") private var instrument = Instrument.piano
    @AppStorage("playsChordOnTap") private var playsChordOnTap = true
    @State private var player = ChordPlayer()
    @State private var progression = Progression(key: Key(tonic: .c, mode: .major))

    var body: some View {
        let key = Key(tonic: tonic, mode: mode)
        let suggestions = progression.suggestions

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    KeyPickers()
                    grid
                    ChordCircleView(
                        chords: key.diatonicChords,
                        last: progression.chords.last,
                        suggestions: suggestions,
                        isEnabled: !progression.isFull,
                        onSelect: add
                    )
                    hints(suggestions)
                }
                .padding()
            }
            .background(Color.studioBackground)
            .navigationTitle("\(key.noteNames[0]) \(mode.title)")
            .onChange(of: key, initial: true) { progression.changeKey(to: key) }
            .toolbar {
                Button { progression.removeLast() } label: {
                    Label("Remove last chord", systemImage: "delete.backward")
                }
                .disabled(progression.chords.isEmpty)
                Button { progression.removeAll() } label: {
                    Label("Clear progression", systemImage: "trash")
                }
                .disabled(progression.chords.isEmpty)
            }
        }
    }

    /// 4 x 4 cells, read by VoiceOver as one element.
    private var grid: some View {
        Grid(horizontalSpacing: 8, verticalSpacing: 8) {
            ForEach(0..<4, id: \.self) { row in
                GridRow {
                    ForEach(0..<4, id: \.self) { column in
                        cell(at: row * 4 + column)
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Progression")
        .accessibilityValue(progression.chords.isEmpty ? String(localized: "Empty") : progression.chords.map(\.name).joined(separator: " "))
    }

    @ViewBuilder
    private func cell(at index: Int) -> some View {
        let shape = RoundedRectangle(cornerRadius: 10)
        if index < progression.chords.count {
            let chord = progression.chords[index]
            let isLast = index == progression.chords.count - 1
            VStack {
                Text(chord.name)
                    .font(.headline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .foregroundStyle(Color.studioText)
                Text(chord.romanNumeral)
                    .font(.caption)
                    .foregroundStyle(Color.studioSecondaryText)
            }
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Color.studioCard, in: shape)
            .overlay { shape.stroke(isLast ? Color.studioAccent : .studioLine, lineWidth: isLast ? 3 : 0.5) }
        } else {
            shape
                .stroke(Color.studioLine, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                .frame(maxWidth: .infinity, minHeight: 56)
        }
    }

    @ViewBuilder
    private func hints(_ suggestions: [ChordSuggestion]) -> some View {
        if progression.isFull {
            Text("The progression is full")
                .foregroundStyle(Color.studioSecondaryText)
        } else if progression.chords.isEmpty {
            Text("Choose a first chord")
                .foregroundStyle(Color.studioSecondaryText)
        } else {
            VStack(spacing: 8) {
                ForEach(suggestions, id: \.chord) { suggestion in
                    if let strength = suggestion.strength, let mood = suggestion.mood {
                        Button { add(suggestion.chord) } label: {
                            HStack {
                                Image(systemName: strength.symbol)
                                    .foregroundStyle(strength.color)
                                Text(suggestion.chord.name)
                                    .bold()
                                    .foregroundStyle(Color.studioText)
                                Spacer()
                                Text(mood.title)
                                    .foregroundStyle(Color.studioSecondaryText)
                            }
                            .padding()
                            .background(Color.studioCard, in: .rect(cornerRadius: 12))
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("\(suggestion.chord.name), \(mood.title)")
                        .accessibilityAddTraits(.isButton)
                    }
                }
            }
        }
    }

    private func add(_ chord: DiatonicChord) {
        guard !progression.isFull else { return }
        progression.append(chord)
        guard playsChordOnTap else { return }
        if instrument == .guitar, let first = chord.guitarFingerings.first {
            player.play(notes: first.midiNotes, strum: true)
        } else {
            player.play(notes: chord.midiNotes, strum: false)
        }
    }
}

#Preview {
    SequencerView()
}
