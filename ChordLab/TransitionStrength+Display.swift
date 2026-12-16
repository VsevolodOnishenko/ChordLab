import ChordLabCore
import SwiftUI

extension TransitionStrength {
    var title: String {
        switch self {
        case .strong: "Естественный переход"
        case .possible: "Возможный переход"
        case .weak: "Слабый переход"
        }
    }

    /// Each strength has its own shape, so the hint reads without color too.
    var symbol: String {
        switch self {
        case .strong: "checkmark.circle.fill"
        case .possible: "circle.lefthalf.filled"
        case .weak: "xmark.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .strong: .green
        case .possible: .yellow
        case .weak: .red
        }
    }
}
