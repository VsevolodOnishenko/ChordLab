import ChordLabCore
import SwiftUI

/// One chord of the key: degree, name, notes and role.
struct ChordCard: View {
    let chord: DiatonicChord
    let isSelected: Bool
    /// How this chord follows the selected one; `nil` when nothing else is selected.
    let transition: TransitionStrength?
    /// The chord's variants that fit the key.
    let variants: [DiatonicChord]
    /// The variant being shown, or `nil` for the triad.
    let selectedVariant: ChordVariant?
    let onSelectCard: () -> Void
    let onSelectVariant: (DiatonicChord) -> Void

    var body: some View {
        VStack(alignment: .leading) {
            Button(action: onSelectCard) { content }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])

            // Variants are separate buttons so VoiceOver reads each full name.
            WrappingRow(spacing: 6) {
                ForEach(variants, id: \.variant) { variant in
                    let isOn = variant.variant == selectedVariant
                    Button { onSelectVariant(variant) } label: {
                        Text(variant.suffix)
                            .font(.subheadline)
                            .bold(isOn)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .foregroundStyle(isOn ? Color.studioBackground : Color.studioText)
                            .background(isOn ? Color.studioAccent : Color.studioLine, in: .rect(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(variant.name)
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
        }
        .padding()
        .background(Color.studioCard, in: .rect(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(isSelected ? Color.studioAccent : .studioLine, lineWidth: isSelected ? 3 : 0.5)
                .allowsHitTesting(false)
        }
    }

    /// The selected variant if it fits the key, otherwise the triad.
    private var shown: DiatonicChord {
        variants.first { $0.variant == selectedVariant } ?? chord
    }

    private var content: some View {
        VStack(alignment: .leading) {
            Text(chord.romanNumeral)
                .foregroundStyle(Color.studioSecondaryText)
            Text(shown.name)
                .font(.title)
                .bold()
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundStyle(Color.studioText)
            Text(shown.noteNames.joined(separator: " "))
                .foregroundStyle(Color.studioSecondaryText)
            Label {
                Text(chord.function.title)
            } icon: {
                Image(systemName: "circle.fill")
                    .foregroundStyle(chord.function.color)
            }
            .font(.subheadline)
            .foregroundStyle(Color.studioText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .topTrailing) {
            Image(systemName: transition?.symbol ?? "circle")
                .font(.title2)
                .foregroundStyle(transition?.color ?? .clear)
                .opacity(transition == nil ? 0 : 1)
                .accessibilityLabel(transition?.title ?? "")
                // The checkmark symbol adds .isSelected on its own; only the outlined card is selected.
                .accessibilityRemoveTraits(.isSelected)
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}

/// Lays out views left to right and wraps to a new line when the width runs out.
///
/// Unlike `LazyVGrid`, it creates every child, so off-screen buttons stay in the accessibility tree.
private struct WrappingRow: Layout {
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(in: proposal.width ?? .infinity, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let frames = arrange(in: bounds.width, subviews: subviews).frames
        for (subview, frame) in zip(subviews, frames) {
            subview.place(at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY), proposal: .unspecified)
        }
    }

    private func arrange(in width: CGFloat, subviews: Subviews) -> (frames: [CGRect], size: CGSize) {
        var frames: [CGRect] = []
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0, maxX: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0, x + size.width > width {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            frames.append(CGRect(origin: CGPoint(x: x, y: y), size: size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            maxX = max(maxX, x - spacing)
        }
        return (frames, CGSize(width: maxX, height: y + rowHeight))
    }
}
