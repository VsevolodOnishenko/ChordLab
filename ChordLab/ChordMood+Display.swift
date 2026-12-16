import ChordLabCore

extension ChordMood {
    var title: String {
        switch self {
        case .brighter: String(localized: "brighter")
        case .darker: String(localized: "darker")
        case .tension: String(localized: "tension")
        case .resolution: String(localized: "resolution")
        }
    }
}
