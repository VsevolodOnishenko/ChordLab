import ChordLabCore
import SwiftUI

/// One chord of the key: degree, name, notes and role.
struct ChordCard: View {
    let chord: DiatonicChord

    var body: some View {
        VStack(alignment: .leading) {
            Text(chord.romanNumeral)
                .foregroundStyle(.secondary)
            Text(chord.name)
                .font(.title)
                .bold()
            Text(chord.notes.map(\.name).joined(separator: " "))
                .foregroundStyle(.secondary)
            Label {
                Text(chord.function.title)
            } icon: {
                Image(systemName: "circle.fill")
                    .foregroundStyle(chord.function.color)
            }
            .font(.subheadline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.fill.tertiary, in: .rect(cornerRadius: 12))
        .accessibilityElement(children: .combine)
    }
}
