import SwiftUI

struct ProfilePickerView: View {
    var profileStore: ProfileStore
    @State private var showingEditor = false

    var body: some View {
        NavigationStack {
            List {
                Section("Preloaded devices") {
                    ForEach(profileStore.seedProfiles) { profile in
                        profileRow(profile)
                    }
                }
                if !profileStore.customProfiles.isEmpty {
                    Section("Custom devices") {
                        ForEach(profileStore.customProfiles) { profile in
                            profileRow(profile)
                        }
                        .onDelete { offsets in
                            offsets.map { profileStore.customProfiles[$0] }
                                .forEach { profileStore.removeCustomProfile($0) }
                        }
                    }
                }
            }
            .navigationTitle("Camera Profiles")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingEditor = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingEditor) {
                ProfileEditView { newProfile in
                    profileStore.addCustomProfile(newProfile)
                }
            }
        }
    }

    private func profileRow(_ profile: CameraProfile) -> some View {
        Button {
            profileStore.selectedProfileID = profile.id
        } label: {
            HStack {
                VStack(alignment: .leading) {
                    Text(profile.displayName)
                        .foregroundStyle(.primary)
                    Text("f/\(profile.aperture, specifier: "%.1f") · ISO \(Int(profile.baseISO)) · \(profile.ownedFilters.map(\.label).joined(separator: ", "))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if profileStore.selectedProfileID == profile.id {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.tint)
                }
            }
        }
    }
}
