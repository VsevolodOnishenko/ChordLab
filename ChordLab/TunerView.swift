import SwiftUI

struct TunerView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView("Скоро здесь будет тюнер", systemImage: "tuningfork")
                .background(Color.studioBackground)
                .navigationTitle("Тюнер")
        }
    }
}
