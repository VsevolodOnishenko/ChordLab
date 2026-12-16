import SwiftUI

/// The app's appearance choice; `nil` color scheme follows the system.
enum AppTheme: String, CaseIterable {
    case system, light, dark

    var title: String {
        switch self {
        case .system: "Как в системе"
        case .light: "Светлая"
        case .dark: "Тёмная"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

/// Lets the user pick the theme and turn chord playback on tap on or off.
struct SettingsView: View {
    @AppStorage("theme") private var theme = AppTheme.system
    @AppStorage("playsChordOnTap") private var playsChordOnTap = true

    var body: some View {
        NavigationStack {
            Form {
                Section("Оформление") {
                    Picker("Тема", selection: $theme) {
                        ForEach(AppTheme.allCases, id: \.self) { theme in
                            Text(theme.title)
                        }
                    }
                }
                Section("Звук") {
                    Toggle("Проигрывать аккорд при нажатии", isOn: $playsChordOnTap)
                }
            }
            .navigationTitle("Настройки")
        }
    }
}

#Preview {
    SettingsView()
}
