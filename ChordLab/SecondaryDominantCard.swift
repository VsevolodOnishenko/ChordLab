import ChordLabCore
import SwiftUI

/// A dominant seventh from outside the key that leads to one of its chords; locked without Pro.
struct SecondaryDominantCard: View {
    let dominant: SecondaryDominant
    let isSelected: Bool
    let isLocked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading) {
                Text(dominant.romanNumeral)
                    .foregroundStyle(Color.studioSecondaryText)
                Text(dominant.name)
                    .font(.title)
                    .bold()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .foregroundStyle(Color.studioText)
                Text(dominant.noteNames.joined(separator: " "))
                    .foregroundStyle(Color.studioSecondaryText)
                Text(verbatim: "→ \(dominant.target.name)")
                    .font(.subheadline)
                    .foregroundStyle(Color.studioText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .topTrailing) {
                if isLocked {
                    Image(systemName: "lock.fill")
                        .foregroundStyle(Color.studioSecondaryText)
                        .accessibilityHidden(true)
                }
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Color.studioCard, in: .rect(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.studioAccent : .studioLine, lineWidth: isSelected ? 3 : 0.5)
                    .allowsHitTesting(false)
            }
            .contentShape(.rect)
            .opacity(isLocked ? 0.5 : 1)
            // On the label, as in ChordCard: on the Button itself the system shows the combined inner text instead.
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(dominant.romanNumeral), \(dominant.name), leads to \(dominant.target.name)")
            .accessibilityValue(isLocked ? Text("Pro") : Text(verbatim: ""))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Explains that chords from outside the key are part of Pro.
struct ProSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Text("Chords from outside the key and lessons are part of Pro. Purchases are coming soon.")
                .foregroundStyle(Color.studioText)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .padding()
                .background(Color.studioBackground)
                .navigationTitle("Pro")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    Button("Done") { dismiss() }
                }
        }
        .presentationDetents([.medium])
    }
}
