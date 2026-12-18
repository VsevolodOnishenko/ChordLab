import ChordLabCore
import SwiftUI

/// The toolbar button that opens the legend.
struct LegendButton: View {
    @Binding var isPresented: Bool

    var body: some View {
        Button { isPresented = true } label: {
            Label("How to read", systemImage: "info.circle")
        }
    }
}

/// Explains roles, numerals, transitions and moods for a beginner.
struct LegendView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    section("Chord roles") {
                        role(.tonic, "Home, where the music rests.")
                        role(.subdominant, "A walk away from home.")
                        role(.dominant, "Tension that pulls back home.")
                    }
                    section("Roman numerals") {
                        Text("The step of the key. Upper case is major, lower case is minor, ° is diminished.")
                    }
                    section("Transitions") {
                        transition(.strong, "Moves the music forward.")
                        transition(.possible, "Works, but steps back.")
                        transition(.weak, "Same role, little movement; fine for a quiet change.")
                    }
                    section("Mood") {
                        Text("Brighter, darker — the colour of the next chord.")
                        Text("Tension — wants to resolve.")
                        Text("Resolution — back home.")
                    }
                    section("Beyond the key") {
                        Text("A dominant seventh a fifth above a chord pulls into it from outside the key: E7 → Am.")
                    }
                    section("Relative key") {
                        Text("The ⇄ button switches to the relative key: the same seven chords with a different home. C major ↔ A minor.")
                    }
                }
                .foregroundStyle(Color.studioText)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            }
            .background(Color.studioBackground)
            .navigationTitle("How to read")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button("Done") { dismiss() }
            }
        }
    }

    private func section(_ title: LocalizedStringKey, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            content()
        }
    }

    private func role(_ function: HarmonicFunction, _ text: LocalizedStringKey) -> some View {
        row(title: function.title, text: text) {
            Image(systemName: "circle.fill").foregroundStyle(function.color)
        }
    }

    private func transition(_ strength: TransitionStrength, _ text: LocalizedStringKey) -> some View {
        row(title: strength.title, text: text) {
            Image(systemName: strength.symbol).foregroundStyle(strength.color)
        }
    }

    private func row(title: String, text: LocalizedStringKey, @ViewBuilder icon: () -> some View) -> some View {
        Label {
            VStack(alignment: .leading) {
                Text(title).bold()
                Text(text).foregroundStyle(Color.studioSecondaryText)
            }
        } icon: {
            icon()
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    LegendView()
}
