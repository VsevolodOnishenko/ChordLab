import ChordLabCore
import SwiftUI

extension HarmonicFunction {
    /// The role in plain words: home, walk, tension.
    var title: String {
        switch self {
        case .tonic: "Дом"
        case .subdominant: "Прогулка"
        case .dominant: "Напряжение"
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
