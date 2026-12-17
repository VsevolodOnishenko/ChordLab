import SwiftUI

@main
struct ChordLabApp: App {
    @AppStorage("theme") private var theme = AppTheme.system

    init() {
        ProgressionStorage.resetIfRequested()
    }

    var body: some Scene {
        WindowGroup {
            TabView {
                KeyView()
                    .tabItem { Label("Chords", systemImage: "pianokeys") }
                SequencerView()
                    .tabItem { Label("Sequencer", systemImage: "circle.grid.cross") }
                TunerView()
                    .tabItem { Label("Tuner", systemImage: "tuningfork") }
                SettingsView()
                    .tabItem { Label("Settings", systemImage: "gearshape") }
            }
            .tint(.studioAccent)
            .preferredColorScheme(theme.colorScheme)
        }
    }
}
