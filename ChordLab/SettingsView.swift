import SwiftUI

/// The app's appearance choice; `nil` color scheme follows the system.
enum AppTheme: String, CaseIterable {
    case system, light, dark

    var title: String {
        switch self {
        case .system: String(localized: "System")
        case .light: String(localized: "Light")
        case .dark: String(localized: "Dark")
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

/// Which instrument the chords screen shows.
enum Instrument: String, CaseIterable {
    case piano, guitar

    var title: String {
        switch self {
        case .piano: String(localized: "Piano")
        case .guitar: String(localized: "Guitar")
        }
    }
}

/// Lets the user pick the theme and turn chord playback on tap on or off.
struct SettingsView: View {
    @AppStorage("theme") private var theme = AppTheme.system
    @AppStorage("instrument") private var instrument = Instrument.piano
    @AppStorage("playsChordOnTap") private var playsChordOnTap = true
    @AppStorage("referenceA4") private var referenceA4 = 440
    @AppStorage("isPro") private var isPro = false
    @Environment(\.openURL) private var openURL

    /// The app's current language, named in itself: English, Русский.
    private var languageName: String {
        let code = Bundle.main.preferredLocalizations.first ?? "en"
        let locale = Locale(identifier: code)
        return locale.localizedString(forLanguageCode: code)?.capitalized(with: locale) ?? code
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Picker("Theme", selection: $theme) {
                        ForEach(AppTheme.allCases, id: \.self) { theme in
                            Text(theme.title)
                        }
                    }
                }
                .listRowBackground(Color.studioCard)
                Section("Instrument") {
                    Picker("Instrument", selection: $instrument) {
                        ForEach(Instrument.allCases, id: \.self) { instrument in
                            Text(instrument.title)
                        }
                    }
                }
                .listRowBackground(Color.studioCard)
                Section("Sound") {
                    Toggle("Play chord on tap", isOn: $playsChordOnTap)
                }
                .listRowBackground(Color.studioCard)
                Section("Tuner") {
                    Stepper("A4: \(referenceA4) Hz", value: $referenceA4, in: 430...450)
                }
                .listRowBackground(Color.studioCard)
                #if DEBUG
                Section {
                    Toggle("Pro (debug)", isOn: $isPro)
                }
                .listRowBackground(Color.studioCard)
                #endif
                Section {
                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            openURL(url)
                        }
                    } label: {
                        LabeledContent("Language", value: languageName)
                    }
                    .tint(.studioText)
                } header: {
                    Text("Language")
                } footer: {
                    Text("Opens ChordLab in iOS Settings.")
                }
                .listRowBackground(Color.studioCard)
            }
            .scrollContentBackground(.hidden)
            .background(Color.studioBackground)
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView()
}
