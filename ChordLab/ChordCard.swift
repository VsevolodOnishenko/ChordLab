import ChordLabCore
import SwiftUI

/// One chord of the key: degree, name, notes and role.
struct ChordCard: View {
    let chord: DiatonicChord
    let isSelected: Bool
    /// How this chord follows the selected one; `nil` when nothing else is selected.
    let transition: TransitionStrength?

    var body: some View {
        VStack(alignment: .leading) {
            Text(chord.romanNumeral)
                .foregroundStyle(Color.studioSecondaryText)
            Text(chord.name)
                .font(.title)
                .bold()
                .foregroundStyle(Color.studioText)
            Text(chord.noteNames.joined(separator: " "))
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
        .padding()
        .background(Color.studioCard, in: .rect(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(isSelected ? Color.studioAccent : .studioLine, lineWidth: isSelected ? 3 : 0.5)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
