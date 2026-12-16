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
    @AppStorage("referenceA4") private var referenceA4 = 440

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
                .listRowBackground(Color.studioCard)
                Section("Звук") {
                    Toggle("Проигрывать аккорд при нажатии", isOn: $playsChordOnTap)
                }
                .listRowBackground(Color.studioCard)
                Section("Тюнер") {
                    Stepper("Ля первой октавы: \(referenceA4) Гц", value: $referenceA4, in: 430...450)
                }
                .listRowBackground(Color.studioCard)
            }
            .scrollContentBackground(.hidden)
            .background(Color.studioBackground)
            .navigationTitle("Настройки")
        }
    }
}

#Preview {
    SettingsView()
}
