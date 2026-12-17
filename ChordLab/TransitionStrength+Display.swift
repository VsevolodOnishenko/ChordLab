import ChordLabCore
import SwiftUI

extension TransitionStrength {
    var title: String {
        switch self {
        case .strong: String(localized: "Natural transition")
        case .possible: String(localized: "Possible transition")
        case .weak: String(localized: "Calm transition")
        }
    }

    /// Each strength has its own shape, so the hint reads without color too.
    var symbol: String {
        switch self {
        case .strong: "checkmark.circle.fill"
        case .possible: "circle.lefthalf.filled"
        case .weak: "minus.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .strong: .green
        case .possible: .yellow
        case .weak: .studioSecondaryText
        }
    }
}
