import SwiftUI

@main
struct ChordLabApp: App {
    @AppStorage("theme") private var theme = AppTheme.system

    var body: some Scene {
        WindowGroup {
            TabView {
                KeyView()
                    .tabItem { Label("Аккорды", systemImage: "pianokeys") }
                TunerView()
                    .tabItem { Label("Тюнер", systemImage: "tuningfork") }
                SettingsView()
                    .tabItem { Label("Настройки", systemImage: "gearshape") }
            }
            .tint(.studioAccent)
            .preferredColorScheme(theme.colorScheme)
        }
    }
}
