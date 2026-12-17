import ChordLabCore
import SwiftUI

/// The list of saved progressions; tapping a row loads it.
struct SavedProgressionsView: View {
    let saved: SavedProgressions
    let onSelect: (SavedProgression) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if saved.items.isEmpty {
                    ContentUnavailableView("No saved progressions", systemImage: "music.note.list")
                } else {
                    List {
                        ForEach(saved.items) { item in
                            row(item)
                                .listRowBackground(Color.studioCard)
                                .swipeActions {
                                    Button("Delete", role: .destructive) {
                                        saved.items.removeAll { $0.id == item.id }
                                    }
                                }
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .background(Color.studioBackground)
            .navigationTitle("Saved progressions")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button("Done") { dismiss() }
            }
        }
    }

    private func row(_ item: SavedProgression) -> some View {
        let key = item.progression.key
        let details = "\(item.chordNames), \(key.noteNames[0]) \(key.mode.title)"
        return Button {
            onSelect(item)
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .foregroundStyle(Color.studioText)
                Text(details)
                    .font(.subheadline)
                    .foregroundStyle(Color.studioSecondaryText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(item.name)
        .accessibilityValue(details)
        .accessibilityAddTraits(.isButton)
    }
}
