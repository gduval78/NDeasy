import Foundation

enum SeedProfiles {
    static let all: [CameraProfile] = [
        CameraProfile(
            deviceName: "DJI Mini 3 Pro",
            aperture: 1.7,
            baseISO: 100,
            ownedFilters: [.nd8, .nd16, .nd32]
        ),
        CameraProfile(
            deviceName: "DJI Mini 5 Pro",
            aperture: 1.7,
            baseISO: 100,
            ownedFilters: [.nd8, .nd32, .nd128]
        ),
        CameraProfile(
            deviceName: "Insta360 X5",
            aperture: 2.2,
            baseISO: 100,
            ownedFilters: [.nd8, .nd16, .nd32]
        ),
        CameraProfile(
            deviceName: "Insta360 Luna Ultra",
            lensLabel: "Wide",
            aperture: 2.0,
            baseISO: 100,
            ownedFilters: [.nd8, .nd32, .nd128]
        ),
        CameraProfile(
            deviceName: "Insta360 Luna Ultra",
            lensLabel: "Tele",
            aperture: 2.2,
            baseISO: 100,
            ownedFilters: [.nd8, .nd32, .nd128]
        )
    ]
}
