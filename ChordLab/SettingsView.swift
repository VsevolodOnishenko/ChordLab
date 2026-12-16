import SwiftUI

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView("Скоро здесь будут настройки", systemImage: "gearshape")
                .navigationTitle("Настройки")
        }
    }
}
