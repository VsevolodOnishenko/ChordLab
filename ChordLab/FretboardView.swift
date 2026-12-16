import ChordLabCore
import SwiftUI

/// A horizontal guitar neck with the current fingering, and buttons to page through the fingerings.
struct FretboardView: View {
    let fingerings: [GuitarFingering]
    let index: Int
    /// Called with the fingering to show next.
    let onSelect: (Int) -> Void

    private let fretCount = 5

    var body: some View {
        let fingering = fingerings.indices.contains(index) ? fingerings[index] : nil

        VStack {
            board(fingering)

            HStack {
                Button("Previous fingering", systemImage: "chevron.left") {
                    onSelect((index - 1 + fingerings.count) % fingerings.count)
                }
                Text(verbatim: "\(index + 1) / \(fingerings.count)")
                    .monospacedDigit()
                    .foregroundStyle(Color.studioSecondaryText)
                Button("Next fingering", systemImage: "chevron.right") {
                    onSelect((index + 1) % fingerings.count)
                }
            }
            .labelStyle(.iconOnly)
            .buttonStyle(.bordered)
            .tint(.studioAccent)
            // Keeps the layout steady when nothing is selected.
            .hidden(fingering == nil)
        }
    }

    private func board(_ fingering: GuitarFingering?) -> some View {
        let pressed = fingering?.frets.compactMap { $0 }.filter { $0 > 0 } ?? []
        // Open-position shapes show the nut; higher ones start at their lowest fret.
        let start = (pressed.max() ?? 0) <= fretCount ? 1 : pressed.min()!

        return Canvas { context, size in
            // × and ○ sit flush with the view's leading edge, in line with the cards below.
            let markX: CGFloat = 6
            let left: CGFloat = 22
            let cell = (size.width - left - 4) / CGFloat(fretCount)
            let top: CGFloat = 8
            // Room under the strings for the first fret's number.
            let gap = (size.height - top - 22) / 5
            func y(_ string: Int) -> CGFloat { top + CGFloat(5 - string) * gap }

            for fret in 0...fretCount {
                var line = Path()
                line.move(to: CGPoint(x: left + CGFloat(fret) * cell, y: top))
                line.addLine(to: CGPoint(x: left + CGFloat(fret) * cell, y: top + 5 * gap))
                let isNut = fret == 0 && start == 1
                context.stroke(line, with: .color(isNut ? .studioText : .studioLine), lineWidth: isNut ? 5 : 1)
            }
            for string in 0..<6 {
                var line = Path()
                line.move(to: CGPoint(x: left, y: y(string)))
                line.addLine(to: CGPoint(x: left + CGFloat(fretCount) * cell, y: y(string)))
                context.stroke(line, with: .color(.studioSecondaryText), lineWidth: 1 + CGFloat(5 - string) * 0.3)
            }

            guard let fingering else { return }
            if start > 1 {
                context.draw(Text(verbatim: "\(start)").font(.callout).foregroundStyle(Color.studioText),
                             at: CGPoint(x: left + cell / 2, y: top + 5 * gap + 12))
            }
            for (string, fret) in fingering.frets.enumerated() {
                switch fret {
                case nil:
                    context.draw(Text("×").font(.body).foregroundStyle(Color.studioSecondaryText),
                                 at: CGPoint(x: markX, y: y(string)))
                case 0:
                    context.draw(Text("○").font(.body).foregroundStyle(Color.studioSecondaryText),
                                 at: CGPoint(x: markX, y: y(string)))
                case let fret?:
                    let center = CGPoint(x: left + (CGFloat(fret - start) + 0.5) * cell, y: y(string))
                    context.fill(Path(ellipseIn: CGRect(x: center.x - 7, y: center.y - 7, width: 14, height: 14)),
                                 with: .color(.studioAccent))
                }
            }
        }
        .frame(height: 120)
        .accessibilityElement()
        .accessibilityLabel("Fretboard")
        .accessibilityValue(fingering.map { Text("\(shape($0)), \(index + 1) of \(fingerings.count)") } ?? Text("No chord selected"))
    }

    /// Frets low string first: `x32010`; frets from 10 go in brackets.
    private func shape(_ fingering: GuitarFingering) -> String {
        fingering.frets.map { fret in
            guard let fret else { return "x" }
            return fret < 10 ? "\(fret)" : "(\(fret))"
        }.joined()
    }
}

private extension View {
    func hidden(_ isHidden: Bool) -> some View {
        opacity(isHidden ? 0 : 1).accessibilityHidden(isHidden).disabled(isHidden)
    }
}

#Preview {
    let chord = Key(tonic: .c, mode: .major).diatonicChords[0]
    FretboardView(fingerings: chord.guitarFingerings, index: 0, onSelect: { _ in })
        .padding()
}
