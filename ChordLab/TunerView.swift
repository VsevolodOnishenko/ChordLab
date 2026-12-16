import ChordLabCore
import SwiftUI

/// Shows the nearest note, how many cents off it is, and an arrow on a scale.
struct TunerView: View {
    @AppStorage("referenceA4") private var referenceA4 = 440
    @State private var listener = PitchListener()
    @Environment(\.openURL) private var openURL

    private static let noteNames = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]

    private var reading: NoteReading? {
        listener.frequency.flatMap { NoteReading(frequency: $0, referenceA4: Double(referenceA4)) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if listener.access == .denied {
                    ContentUnavailableView {
                        Label("No Microphone Access", systemImage: "mic.slash")
                    } description: {
                        Text("Allow access in iOS Settings to tune your instrument.")
                    } actions: {
                        Button("Open Settings") {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                openURL(url)
                            }
                        }
                    }
                } else {
                    readout
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.studioBackground)
            .navigationTitle("Tuner")
        }
        .onAppear { Task { await listener.start() } }
        .onDisappear { listener.stop() }
    }

    private var readout: some View {
        let cents = reading?.cents ?? 0
        let isInTune = reading != nil && abs(cents) <= 5
        return VStack(spacing: 24) {
            Spacer()
            VStack(spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(reading.map { Self.noteNames[$0.pitchClass.rawValue] } ?? "—")
                        .font(.system(size: 96, weight: .semibold, design: .rounded))
                    if let reading {
                        Text("\(reading.octave)")
                            .font(.title)
                            .foregroundStyle(Color.studioSecondaryText)
                    }
                }
                .foregroundStyle(reading == nil ? Color.studioSecondaryText : Color.studioText)
                if let reading, let frequency = listener.frequency {
                    Text(Self.centsText(reading.cents)).font(.title2.monospacedDigit())
                    Text("\(frequency.formatted(.number.precision(.fractionLength(1)))) Hz")
                        .font(.subheadline)
                        .foregroundStyle(Color.studioSecondaryText)
                } else {
                    Text("Play a note").font(.title2).foregroundStyle(Color.studioSecondaryText)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spokenText)

            VStack(spacing: 8) {
                scale(cents: cents, color: isInTune ? .functionTonic : .studioAccent)
                    .opacity(reading == nil ? 0.3 : 1)
                    .animation(.smooth, value: cents)
                (isInTune ? Text("In tune") : Text(verbatim: " "))
                    .font(.headline)
                    .foregroundStyle(Color.functionTonic)
            }
            .accessibilityHidden(true)
            Spacer()
            Text("A4 = \(referenceA4) Hz")
                .font(.footnote)
                .foregroundStyle(Color.studioSecondaryText)
        }
        .padding()
    }

    /// A horizontal scale from -50 to +50 cents with a mark at the center and an arrow.
    private func scale(cents: Double, color: Color) -> some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            ZStack(alignment: .leading) {
                Capsule().fill(Color.studioLine).frame(height: 4).offset(y: 18)
                Rectangle().fill(Color.studioText).frame(width: 2, height: 24)
                    .offset(x: width / 2 - 1, y: 8)
                Image(systemName: "arrowtriangle.down.fill")
                    .font(.title)
                    .foregroundStyle(color)
                    .offset(x: width * (cents + 50) / 100 - 14)
            }
        }
        .frame(height: 40)
    }

    private static func centsText(_ cents: Double) -> String {
        let value = Int(cents.rounded())
        return value > 0 ? "+\(value) ¢" : value < 0 ? "−\(-value) ¢" : "0 ¢"
    }

    private var spokenText: String {
        guard let reading else { return String(localized: "Play a note") }
        let note = "\(Self.noteNames[reading.pitchClass.rawValue])\(reading.octave)"
        let value = Int(reading.cents.rounded())
        if abs(reading.cents) <= 5 { return String(localized: "\(note), in tune") }
        return value > 0
            ? String(localized: "\(note), \(value) cents sharp")
            : String(localized: "\(note), \(-value) cents flat")
    }
}

#Preview {
    TunerView()
}
