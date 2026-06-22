import Foundation

struct CameraProfile: Identifiable, Codable, Hashable {
    let id: UUID
    var deviceName: String
    var lensLabel: String?
    var aperture: Double
    var baseISO: Double
    var ownedFilters: [NDFilter]

    init(
        id: UUID = UUID(),
        deviceName: String,
        lensLabel: String? = nil,
        aperture: Double,
        baseISO: Double,
        ownedFilters: [NDFilter]
    ) {
        self.id = id
        self.deviceName = deviceName
        self.lensLabel = lensLabel
        self.aperture = aperture
        self.baseISO = baseISO
        self.ownedFilters = ownedFilters
    }

    var displayName: String {
        guard let lensLabel else { return deviceName }
        return "\(deviceName) — \(lensLabel)"
    }
}
