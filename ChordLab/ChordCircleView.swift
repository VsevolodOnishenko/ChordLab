import ChordLabCore
import SwiftUI

/// The key's seven triads on a ring, I at the top, with arrows from the last chord to each suggestion.
struct ChordCircleView: View {
    let chords: [DiatonicChord]
    let last: DiatonicChord?
    let suggestions: [ChordSuggestion]
    let isEnabled: Bool
    let onSelect: (DiatonicChord) -> Void

    /// Grows with Dynamic Type; the ring grows with it.
    @ScaledMetric(relativeTo: .subheadline) private var scaledButtonSize: CGFloat = 48
    @ScaledMetric(relativeTo: .subheadline) private var maxSide: CGFloat = 270

    private func point(of chord: DiatonicChord, center: CGPoint, radius: CGFloat) -> CGPoint {
        let angle = Double(chord.degree - 1) / Double(chords.count) * 2 * .pi - .pi / 2
        return CGPoint(x: center.x + radius * cos(angle), y: center.y + radius * sin(angle))
    }

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            // Capped so neighbouring circles never overlap.
            let buttonSize = min(scaledButtonSize, side * 0.29)
            let radius = (side - buttonSize) / 2
            let center = CGPoint(x: proxy.size.width / 2, y: proxy.size.height / 2)
            ZStack {
                if let last {
                    ForEach(suggestions, id: \.chord) { suggestion in
                        if let strength = suggestion.strength {
                            Arrow(from: point(of: last, center: center, radius: radius), to: point(of: suggestion.chord, center: center, radius: radius), inset: buttonSize / 2 + 2)
                                .stroke(strength.color, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round, dash: strength == .weak ? [4, 4] : []))
                                .opacity(0.8)
                        }
                    }
                }
                ForEach(chords) { chord in
                    let isLast = chord.degree == last?.degree
                    Button { onSelect(chord) } label: {
                        Text(chord.name)
                            .font(.subheadline.bold())
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                            .foregroundStyle(isLast ? Color.studioBackground : Color.studioText)
                            .frame(width: buttonSize, height: buttonSize)
                            .background(isLast ? Color.studioAccent : Color.studioCard, in: .circle)
                            .overlay { Circle().stroke(isLast ? Color.studioAccent : .studioLine, lineWidth: isLast ? 3 : 0.5) }
                    }
                    .buttonStyle(.plain)
                    .disabled(!isEnabled)
                    .accessibilityLabel(chord.name)
                    .accessibilityAddTraits(isLast ? .isSelected : [])
                    .position(point(of: chord, center: center, radius: radius))
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: maxSide)
        .frame(maxWidth: .infinity)
    }
}

/// A line with an arrowhead at `to`, both ends pulled in by `inset`.
private struct Arrow: Shape {
    let from: CGPoint
    let to: CGPoint
    let inset: CGFloat

    func path(in rect: CGRect) -> Path {
        let dx = to.x - from.x, dy = to.y - from.y
        let length = hypot(dx, dy)
        guard length > 2 * inset else { return Path() }
        let (ux, uy) = (dx / length, dy / length)
        let start = CGPoint(x: from.x + ux * inset, y: from.y + uy * inset)
        let end = CGPoint(x: to.x - ux * inset, y: to.y - uy * inset)
        let head: CGFloat = 8
        var path = Path()
        path.move(to: start)
        path.addLine(to: end)
        for side in [-1.0, 1.0] {
            let angle = side * 0.45
            let (c, s) = (cos(angle), sin(angle))
            path.move(to: end)
            path.addLine(to: CGPoint(x: end.x - head * (ux * c - uy * s), y: end.y - head * (ux * s + uy * c)))
        }
        return path
    }
}
