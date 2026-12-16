import ChordLabCore
import SwiftUI

extension HarmonicFunction {
    /// The role in plain words: home, walk, tension.
    var title: String {
        switch self {
        case .tonic: String(localized: "Tonic")
        case .subdominant: String(localized: "Subdominant")
        case .dominant: String(localized: "Dominant")
        }
    }

    var color: Color {
        switch self {
        case .tonic: .functionTonic
        case .subdominant: .functionSubdominant
        case .dominant: .functionDominant
        }
    }
}
