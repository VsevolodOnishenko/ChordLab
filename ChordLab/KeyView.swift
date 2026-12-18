import ChordLabCore
import SwiftUI

/// Picks a key and shows its seven diatonic chords.
struct KeyView: View {
    @AppStorage("tonic") private var tonic = PitchClass.c
    @AppStorage("mode") private var mode = ScaleMode.major
    @AppStorage("instrument") private var instrument = Instrument.piano
    @AppStorage("playsChordOnTap") private var playsChordOnTap = true
    @AppStorage("isPro") private var isPro = false
    // Not observable: @State only keeps one player alive for the view's lifetime.
    @State private var player = ChordPlayer()
    /// The degree, not the chord, so switching keys keeps the same step selected.
    @State private var selectedDegree: Int?
    /// `nil` shows the triad.
    @State private var selectedVariant: ChordVariant?
    /// Which of the chord's guitar fingerings is shown.
    @State private var fingeringIndex = 0
    /// The target degree of the selected secondary dominant; never set together with `selectedDegree`.
    @State private var selectedDominant: Int?
    @State private var showsProSheet = false
    @State private var showsLegend = false
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let key = Key(tonic: tonic, mode: mode)
        let chords = key.diatonicChords
        let triad = chords.first { $0.degree == selectedDegree }
        // A variant missing from this key falls back to the triad.
        let selected = triad.flatMap { triad in
            key.variants(of: triad).first { $0.variant == selectedVariant } ?? triad
        }
        let dominants = key.secondaryDominants
        let dominant = isPro ? dominants.first { $0.target.degree == selectedDominant } : nil
        let shownMidi = dominant?.midiNotes ?? selected?.midiNotes ?? []
        let shownNames = dominant?.noteNames ?? selected?.noteNames ?? []
        let fingerings = instrument == .guitar ? dominant?.guitarFingerings ?? selected?.guitarFingerings ?? [] : []
        let title = "\(key.noteNames[0]) \(mode.title)"
        let relativeTitle = "\(key.relative.noteNames[0]) \(key.relative.mode.title)"

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading) {
                    KeyPickers()

                    switch instrument {
                    case .piano:
                        KeyboardView(midiNotes: shownMidi, noteNames: shownNames)
                    case .guitar:
                        FretboardView(fingerings: fingerings, index: fingeringIndex) { index in
                            fingeringIndex = index
                            if playsChordOnTap { player.play(notes: fingerings[index].midiNotes, strum: true) }
                        }
                    }

                    // Not lazy: all seven cards and their variant buttons exist for VoiceOver and UI tests.
                    CardGrid(columns: dynamicTypeSize.isAccessibilitySize ? 1 : 2, spacing: 8) {
                        ForEach(chords) { chord in
                            ChordCard(
                                chord: chord,
                                isSelected: chord.degree == selected?.degree,
                                transition: chord.degree == selected?.degree ? nil : selected?.transition(to: chord),
                                variants: key.variants(of: chord),
                                selectedVariant: chord.degree == selected?.degree ? selected?.variant : nil,
                                onSelectCard: {
                                    if chord.degree == selectedDegree, selectedVariant == nil {
                                        selectedDegree = nil
                                        selectedVariant = nil
                                    } else {
                                        select(chord)
                                    }
                                },
                                onSelectVariant: { select($0) }
                            )
                        }
                    }

                    HStack {
                        Text("Beyond the key")
                            .font(.headline)
                            .foregroundStyle(Color.studioText)
                        Text("Pro")
                            .font(.caption.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .foregroundStyle(Color.studioBackground)
                            .background(Color.studioAccent, in: .capsule)
                    }
                    .padding(.top)
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isHeader)

                    CardGrid(columns: dynamicTypeSize.isAccessibilitySize ? 1 : 2, spacing: 8) {
                        ForEach(dominants) { item in
                            SecondaryDominantCard(
                                dominant: item,
                                isSelected: dominant == item,
                                isLocked: !isPro,
                                action: { tap(item) }
                            )
                        }
                    }
                }
                .padding()
            }
            .background(Color.studioBackground)
            .navigationTitle(title)
            // Also covers key changes, which can change the selected chord.
            .onChange(of: selected) { fingeringIndex = 0 }
            .onChange(of: key) { selectedDominant = nil }
            .onChange(of: selectedDominant) { fingeringIndex = 0 }
            .sheet(isPresented: $showsProSheet) { ProSheet() }
            .sheet(isPresented: $showsLegend) { LegendView() }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { LegendButton(isPresented: $showsLegend) }
                ToolbarItem(placement: .topBarTrailing) {
                    let relative = key.relative
                    Button {
                        // Both keys share chords, so keep the same chord and variant, found by name.
                        let name = triad?.name
                        tonic = relative.tonic
                        mode = relative.mode
                        selectedDegree = relative.diatonicChords.first { $0.name == name }?.degree
                    } label: {
                        // A toolbar shows a Label as its icon only; the title must stay visible.
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.left.arrow.right")
                            Text(relativeTitle)
                        }
                    }
                    .accessibilityLabel(relativeTitle)
                    .accessibilityHint("Switches to the relative key with the same chords")
                }
            }
        }
    }

    private func tap(_ dominant: SecondaryDominant) {
        guard isPro else {
            showsProSheet = true
            return
        }
        if selectedDominant == dominant.target.degree {
            selectedDominant = nil
            return
        }
        selectedDominant = dominant.target.degree
        selectedDegree = nil
        selectedVariant = nil
        fingeringIndex = 0
        if playsChordOnTap {
            if instrument == .guitar, let first = dominant.guitarFingerings.first {
                player.play(notes: first.midiNotes, strum: true)
            } else {
                player.play(notes: dominant.midiNotes, strum: false)
            }
        }
    }

    private func select(_ chord: DiatonicChord) {
        selectedDominant = nil
        selectedDegree = chord.degree
        selectedVariant = chord.variant
        fingeringIndex = 0
        if playsChordOnTap {
            if instrument == .guitar, let first = chord.guitarFingerings.first {
                player.play(notes: first.midiNotes, strum: true)
            } else {
                player.play(notes: chord.midiNotes, strum: false)
            }
        }
    }
}

/// The tonic picker and the major/minor switch; they change the key shared by all screens.
struct KeyPickers: View {
    @AppStorage("tonic") private var tonic = PitchClass.c
    @AppStorage("mode") private var mode = ScaleMode.major

    var body: some View {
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
    }
}

#Preview {
    KeyView()
}
