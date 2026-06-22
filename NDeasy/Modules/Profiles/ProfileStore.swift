import Foundation
import Observation

@Observable
final class ProfileStore {
    private static let storageKey = "NDeasy.customProfiles"

    var seedProfiles: [CameraProfile] = SeedProfiles.all
    var customProfiles: [CameraProfile] = []
    var selectedProfileID: UUID?

    var allProfiles: [CameraProfile] { seedProfiles + customProfiles }

    var selectedProfile: CameraProfile? {
        allProfiles.first { $0.id == selectedProfileID }
    }

    init() {
        loadCustomProfiles()
    }

    func addCustomProfile(_ profile: CameraProfile) {
        customProfiles.append(profile)
        saveCustomProfiles()
    }

    /// Adds a camera from the preloaded catalog to "my cameras", as a new profile
    /// with no ND filters — the user picks the model, then adds the filters they
    /// actually own themselves.
    func addCameraFromCatalog(_ seed: CameraProfile) {
        let profile = CameraProfile(
            deviceName: seed.deviceName,
            lensLabel: seed.lensLabel,
            aperture: seed.aperture,
            baseISO: seed.baseISO,
            ownedFilters: []
        )
        addCustomProfile(profile)
        selectedProfileID = profile.id
    }

    func updateProfile(_ profile: CameraProfile) {
        if let index = customProfiles.firstIndex(where: { $0.id == profile.id }) {
            customProfiles[index] = profile
            saveCustomProfiles()
        } else if let index = seedProfiles.firstIndex(where: { $0.id == profile.id }) {
            seedProfiles[index] = profile
        }
    }

    func removeCustomProfile(_ profile: CameraProfile) {
        customProfiles.removeAll { $0.id == profile.id }
        saveCustomProfiles()
    }

    private func loadCustomProfiles() {
        guard let data = UserDefaults.standard.data(forKey: Self.storageKey),
              let decoded = try? JSONDecoder().decode([CameraProfile].self, from: data) else { return }
        customProfiles = decoded
    }

    private func saveCustomProfiles() {
        guard let data = try? JSONEncoder().encode(customProfiles) else { return }
        UserDefaults.standard.set(data, forKey: Self.storageKey)
    }
}
