import SwiftUI

@main
struct ChordLabApp: App {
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
        }
    }
}
