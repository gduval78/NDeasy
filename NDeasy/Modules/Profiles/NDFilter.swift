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
    static let nd2 = NDFilter(stops: 1, label: "ND2")
    static let nd4 = NDFilter(stops: 2, label: "ND4")
    static let nd8 = NDFilter(stops: 3, label: "ND8")
    static let nd16 = NDFilter(stops: 4, label: "ND16")
    static let nd32 = NDFilter(stops: 5, label: "ND32")
    static let nd64 = NDFilter(stops: 6, label: "ND64")
    static let nd128 = NDFilter(stops: 7, label: "ND128")
    static let nd256 = NDFilter(stops: 8, label: "ND256")
    static let nd512 = NDFilter(stops: 9, label: "ND512")
    static let nd1024 = NDFilter(stops: 10, label: "ND1024")

    /// Full theoretical ND scale, ND2 through ND1024, independent of what the user owns.
    static let theoreticalScale: [NDFilter] = [
        .nd2, .nd4, .nd8, .nd16, .nd32, .nd64, .nd128, .nd256, .nd512, .nd1024
    ]
}
