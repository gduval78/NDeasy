import Foundation

struct NDFilter: Identifiable, Codable, Hashable {
    let id: UUID
    var stops: Double
    var label: String

    init(id: UUID = UUID(), stops: Double, label: String) {
        self.id = id
        self.stops = stops
        self.label = label
    }
}

extension NDFilter {
    static let nd8 = NDFilter(stops: 3, label: "ND8")
    static let nd16 = NDFilter(stops: 4, label: "ND16")
    static let nd32 = NDFilter(stops: 5, label: "ND32")
    static let nd128 = NDFilter(stops: 7, label: "ND128")
}
