import SwiftUI

struct ProfilePickerView: View {
    var profileStore: ProfileStore
    @State private var showingManualEditor = false
    @State private var editingProfile: CameraProfile?

    var body: some View {
        NavigationStack {
            List {
                Section("My cameras") {
                    if profileStore.customProfiles.isEmpty {
                        Text("No camera added yet. Add one from the catalog or enter one manually.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    ForEach(profileStore.customProfiles) { profile in
                        profileRow(profile)
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    profileStore.removeCustomProfile(profile)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }
            }
            .navigationTitle("Camera Profiles")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        ForEach(profileStore.seedProfiles) { seed in
                            Button(seed.displayName) {
                                profileStore.addCameraFromCatalog(seed)
                            }
                        }
                        Divider()
                        Button("Enter manually…") {
                            showingManualEditor = true
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingManualEditor) {
                ProfileEditView { newProfile in
                    profileStore.addCustomProfile(newProfile)
                }
            }
            .sheet(item: $editingProfile) { profile in
                ProfileEditView(profile: profile) { updated in
                    profileStore.updateProfile(updated)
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
                    Text(verbatim: "f/\(String(format: "%.1f", profile.aperture)) · ISO \(Int(profile.baseISO)) · \(filtersSummary(profile))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if profileStore.selectedProfileID == profile.id {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.tint)
                }
                Button {
                    editingProfile = profile
                } label: {
                    Image(systemName: "pencil")
                }
                .buttonStyle(.borderless)
            }
        }
    }

    private func filtersSummary(_ profile: CameraProfile) -> String {
        guard !profile.ownedFilters.isEmpty else {
            return String(localized: "No ND filter")
        }
        return profile.ownedFilters.map(\.label).joined(separator: ", ")
    }
}
