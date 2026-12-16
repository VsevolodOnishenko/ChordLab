import ChordLabCore

extension ScaleMode {
    var title: String {
        switch self {
        case .major: String(localized: "major")
        case .minor: String(localized: "minor")
        }
    }
}
