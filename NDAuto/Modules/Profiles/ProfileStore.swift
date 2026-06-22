import Foundation
import Observation

@Observable
final class ProfileStore {
    private static let storageKey = "NDAuto.customProfiles"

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
