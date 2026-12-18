import ChordLabCore
import SwiftUI

/// Builds a progression of up to 8 chords, with hints for what to play next.
struct SequencerView: View {
    @AppStorage("tonic") private var tonic = PitchClass.c
    @AppStorage("mode") private var mode = ScaleMode.major
    @AppStorage("instrument") private var instrument = Instrument.piano
    @AppStorage("playsChordOnTap") private var playsChordOnTap = true
    @AppStorage("tempo") private var tempo = 90
    @AppStorage("metronome") private var metronome = true
    @Environment(\.scenePhase) private var scenePhase
    @State private var playbackTask: Task<Void, Never>?
    @State private var playingIndex: Int?
    @State private var player = ChordPlayer()
    @State private var progression = ProgressionStorage.load(Progression.self, key: ProgressionStorage.currentKey)
        ?? Progression(key: Key(tonic: .c, mode: .major))
    @State private var saved = SavedProgressions()
    @State private var showsList = false
    @State private var showsLegend = false
    @State private var selectedIndex: Int?
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var showsSaveAlert = false
    @State private var saveName = ""

    var body: some View {
        let key = Key(tonic: tonic, mode: mode)
        let suggestions = progression.suggestions(at: selectedIndex ?? progression.chords.count)

        NavigationStack {
            VStack(spacing: 0) {
                if dynamicTypeSize.isAccessibilitySize {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            pinned
                            scrolling(key, suggestions)
                        }
                        .padding()
                    }
                } else {
                    pinned
                        .fixedSize(horizontal: false, vertical: true)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .overlay(alignment: .bottom) { Color.studioLine.frame(height: 0.5) }
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) { scrolling(key, suggestions) }
                            .padding()
                    }
                }
            }
            .background(Color.studioBackground)
            .navigationTitle("\(key.noteNames[0]) \(mode.title)")
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: key, initial: true) { progression.changeKey(to: key) }
            .onChange(of: progression.chords.isEmpty) { _, isEmpty in if isEmpty { stop() } }
            .onChange(of: scenePhase) { _, phase in if phase != .active { stop() } }
            .onChange(of: progression) { _, new in ProgressionStorage.save(new, key: ProgressionStorage.currentKey) }
            .onDisappear(perform: stop)
            .sheet(isPresented: $showsList) {
                SavedProgressionsView(saved: saved, onSelect: load)
            }
            .sheet(isPresented: $showsLegend) { LegendView() }
            .alert("Save progression", isPresented: $showsSaveAlert) {
                TextField("Name", text: $saveName)
                Button("Save", action: save)
                Button("Cancel", role: .cancel) {}
            }
            .toolbar { toolbarContent }
        }
    }

    private var pinned: some View {
        VStack(alignment: .leading, spacing: 16) {
            KeyPickers()
            grid
            controls
        }
    }

    @ViewBuilder
    private func scrolling(_ key: Key, _ suggestions: [ChordSuggestion]) -> some View {
        ChordCircleView(
            chords: key.diatonicChords,
            last: selectedIndex.map { $0 > 0 ? progression.chords[$0 - 1] : nil } ?? progression.chords.last,
            suggestions: suggestions,
            isEnabled: selectedIndex != nil || !progression.isFull,
            onSelect: choose
        )
        hints(suggestions)
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button { showsList = true } label: {
                Label("Saved progressions", systemImage: "list.bullet")
            }
        }
        ToolbarItem(placement: .topBarLeading) { LegendButton(isPresented: $showsLegend) }
        // The key pickers already show the key; the title would only squeeze the buttons into an overflow menu.
        ToolbarItem(placement: .principal) { Color.clear.frame(width: 0, height: 0) }
        ToolbarItem(placement: .topBarLeading) {
            NavigationLink { LessonListView() } label: {
                Label("Lessons", systemImage: "graduationcap")
            }
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                saveName = chordNames
                showsSaveAlert = true
            } label: {
                Label("Save progression", systemImage: "bookmark")
            }
            .disabled(progression.chords.isEmpty)
        }
        ToolbarItemGroup(placement: .topBarTrailing) {
            Button {
                selectedIndex = nil
                progression.removeLast()
            } label: {
                Label("Remove last chord", systemImage: "delete.backward")
            }
            .disabled(progression.chords.isEmpty)
            Button {
                selectedIndex = nil
                progression.removeAll()
            } label: {
                Label("Clear progression", systemImage: "trash")
            }
            .disabled(progression.chords.isEmpty)
        }
    }

    /// 2 x 4 cells, read by VoiceOver as one element.
    private var grid: some View {
        Grid(horizontalSpacing: 8, verticalSpacing: 8) {
            ForEach(0..<2, id: \.self) { row in
                GridRow {
                    ForEach(0..<4, id: \.self) { column in
                        cell(at: row * 4 + column)
                    }
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Progression")
        .accessibilityValue(progression.chords.isEmpty ? String(localized: "Empty") : progression.chords.map(\.name).joined(separator: " "))
    }

    private var controls: some View {
        // Large text splits the row in two so "90 BPM" is never cut off.
        let layout = dynamicTypeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading)) : AnyLayout(HStackLayout())
        return layout {
            HStack {
                Button(action: togglePlayback) {
                    Label(playbackTask == nil ? "Play" : "Stop", systemImage: playbackTask == nil ? "play.fill" : "stop.fill")
                        .labelStyle(.iconOnly)
                        .frame(width: 44, height: 44)
                }
                .disabled(progression.chords.isEmpty)
                if !dynamicTypeSize.isAccessibilitySize { tempoControls }
                Toggle(isOn: $metronome) {
                    Label("Metronome", systemImage: "metronome")
                        .labelStyle(.iconOnly)
                }
                .toggleStyle(MetronomeToggleStyle())
            }
            if dynamicTypeSize.isAccessibilitySize { tempoControls }
        }
        .frame(minHeight: 44)
    }

    private var tempoControls: some View {
        HStack {
            Text("\(tempo) BPM")
                .monospacedDigit()
                .accessibilityHidden(true)
            Stepper("Tempo", value: $tempo, in: 40...200, step: 5)
                .labelsHidden()
                .accessibilityValue("\(tempo) BPM")
        }
    }

    private var chordNames: String {
        progression.chords.map(\.name).joined(separator: " ")
    }

    private func save() {
        let trimmed = saveName.trimmingCharacters(in: .whitespacesAndNewlines)
        saved.items.insert(SavedProgression(name: trimmed.isEmpty ? chordNames : trimmed, progression: progression), at: 0)
    }

    private func load(_ item: SavedProgression) {
        stop()
        tonic = item.progression.key.tonic
        mode = item.progression.key.mode
        progression = item.progression
        selectedIndex = nil
        showsList = false
    }

    private func togglePlayback() {
        if playbackTask == nil { play() } else { stop() }
    }

    /// Plays the progression in a loop, one 4-beat bar per chord. Tempo, metronome and chords are re-read every beat or bar.
    private func play() {
        guard !progression.chords.isEmpty else { return }
        let player = player
        playbackTask = Task {
            let clock = ContinuousClock()
            var deadline = clock.now
            var index = 0
            while !Task.isCancelled, !progression.chords.isEmpty {
                if index >= progression.chords.count { index = 0 }
                let chord = progression.chords[index]
                playingIndex = index
                if instrument == .guitar, let first = chord.guitarFingerings.first {
                    player.hold(notes: first.midiNotes, strum: true)
                } else {
                    player.hold(notes: chord.midiNotes, strum: false)
                }
                for beat in 0..<4 {
                    if metronome { player.click(accent: beat == 0) }
                    deadline += .seconds(60.0 / Double(tempo))
                    try? await clock.sleep(until: deadline)
                    if Task.isCancelled { return }
                }
                player.release()
                index += 1
            }
        }
    }

    private func stop() {
        playbackTask?.cancel()
        playbackTask = nil
        playingIndex = nil
        player.release()
    }

    @ViewBuilder
    private func cell(at index: Int) -> some View {
        let shape = RoundedRectangle(cornerRadius: 10)
        if index < progression.chords.count {
            let chord = progression.chords[index]
            let isLast = index == progression.chords.count - 1
            let isPlaying = index == playingIndex
            let isSelected = index == selectedIndex
            Button { selectedIndex = isSelected ? nil : index } label: {
                VStack {
                    Text(chord.name)
                        .font(.headline)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .foregroundStyle(isPlaying ? Color.studioBackground : .studioText)
                    Text(chord.romanNumeral)
                        .font(.caption)
                        .foregroundStyle(isPlaying ? Color.studioBackground : .studioSecondaryText)
                }
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(isPlaying ? Color.studioAccent : isSelected ? Color.studioAccent.opacity(0.2) : .studioCard, in: shape)
                .overlay {
                    let highlighted = isSelected || (isLast && selectedIndex == nil)
                    shape.stroke(highlighted ? Color.studioAccent : .studioLine, lineWidth: highlighted ? 3 : 0.5)
                }
                .contentShape(shape)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Chord \(index + 1), \(chord.name)")
            .accessibilityHint("Double-tap to replace or delete")
            .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        } else {
            shape
                .stroke(Color.studioLine, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                .frame(maxWidth: .infinity, minHeight: 56)
        }
    }

    @ViewBuilder
    private func hints(_ suggestions: [ChordSuggestion]) -> some View {
        if let index = selectedIndex, index < progression.chords.count {
            VStack(spacing: 8) {
                HStack {
                    Text("Replace \(progression.chords[index].name)")
                        .foregroundStyle(Color.studioSecondaryText)
                    Spacer()
                    Button(role: .destructive) {
                        progression.remove(at: index)
                        selectedIndex = nil
                    } label: {
                        Label("Delete chord", systemImage: "trash")
                    }
                }
                suggestionRows(suggestions)
            }
        } else if progression.isFull {
            Text("The progression is full")
                .foregroundStyle(Color.studioSecondaryText)
        } else if progression.chords.isEmpty {
            Text("Choose a first chord")
                .foregroundStyle(Color.studioSecondaryText)
        } else {
            VStack(spacing: 8) { suggestionRows(suggestions) }
        }
    }

    private func suggestionRows(_ suggestions: [ChordSuggestion]) -> some View {
        Group {
            ForEach(suggestions, id: \.chord) { suggestion in
                if let strength = suggestion.strength, let mood = suggestion.mood {
                    Button { choose(suggestion.chord) } label: {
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

    private func choose(_ chord: DiatonicChord) {
        if let index = selectedIndex {
            progression.replace(at: index, with: chord)
            selectedIndex = nil
        } else {
            guard !progression.isFull else { return }
            progression.append(chord)
        }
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

/// A 44 x 44 button that looks on or off at a glance.
private struct MetronomeToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button { configuration.isOn.toggle() } label: {
            Image(systemName: configuration.isOn ? "metronome.fill" : "metronome")
                .font(.system(size: 17))
                .foregroundStyle(configuration.isOn ? Color.studioBackground : .studioSecondaryText)
                .frame(width: 44, height: 44)
                .background(configuration.isOn ? Color.studioAccent : .studioCard, in: .capsule)
                .overlay { if !configuration.isOn { Capsule().stroke(Color.studioLine, lineWidth: 0.5) } }
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation { Toggle(isOn: configuration.$isOn) { configuration.label } }
    }
}
