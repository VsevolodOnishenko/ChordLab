import ChordLabCore
import SwiftUI

/// Two octaves and a bit from middle C with the chord's notes highlighted.
struct KeyboardView: View {
    /// Empty when no chord is selected.
    let midiNotes: [Int]
    let noteNames: [String]

    /// MIDI notes on the keyboard; every close-position chord and variant from `midiNotes` fits (up to 85); it ends on a white key, D.
    private let notes = 60..<87

    var body: some View {
        let highlighted = Set(midiNotes)

        Canvas { context, size in
            let whiteNotes = notes.filter { !isBlack($0) }
            let whiteWidth = size.width / CGFloat(whiteNotes.count)

            for (index, note) in whiteNotes.enumerated() {
                let rect = CGRect(x: CGFloat(index) * whiteWidth, y: 0, width: whiteWidth, height: size.height)
                    .insetBy(dx: 1, dy: 0)
                let key = Path(roundedRect: rect, cornerRadius: 4)
                context.fill(key, with: .color(highlighted.contains(note) ? .studioKeyHighlight : .studioWhiteKey))
                context.stroke(key, with: .color(.studioLine))
            }

            // A black key sits on the border after each white key that has a sharp.
            for (index, note) in whiteNotes.enumerated() where isBlack(note + 1) && notes.contains(note + 1) {
                let rect = CGRect(x: CGFloat(index + 1) * whiteWidth - whiteWidth * 0.3, y: 0,
                                  width: whiteWidth * 0.6, height: size.height * 0.6)
                context.fill(Path(roundedRect: rect, cornerRadius: 3),
                             with: .color(highlighted.contains(note + 1) ? .studioKeyHighlight : .studioBlackKey))
            }
        }
        .frame(height: 120)
        .accessibilityElement()
        .accessibilityLabel("Keyboard")
        .accessibilityValue(noteNames.isEmpty ? Text("No chord selected") : Text(noteNames.joined(separator: " ")))
    }

    private func isBlack(_ note: Int) -> Bool {
        [1, 3, 6, 8, 10].contains(note % 12)
    }
}

#Preview {
    let chord = Key(tonic: .e, mode: .major).diatonicChords[0]
    KeyboardView(midiNotes: chord.midiNotes, noteNames: chord.noteNames)
        .padding()
}
