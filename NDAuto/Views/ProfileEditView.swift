import SwiftUI

struct ProfileEditView: View {
    var onSave: (CameraProfile) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var deviceName = ""
    @State private var lensLabel = ""
    @State private var aperture = ""
    @State private var baseISO = "100"
    @State private var selectedFilters: Set<NDFilter> = []

    private let availableFilters: [NDFilter] = [.nd8, .nd16, .nd32, .nd128]

    var body: some View {
        NavigationStack {
            Form {
                Section("Device") {
                    TextField("Device name", text: $deviceName)
                    TextField("Lens label (optional)", text: $lensLabel)
                }
                Section("Optics") {
                    TextField("Aperture (f-number)", text: $aperture)
                        .keyboardType(.decimalPad)
                    TextField("Base ISO", text: $baseISO)
                        .keyboardType(.numberPad)
                }
                Section("Owned ND filters") {
                    ForEach(availableFilters) { filter in
                        Button {
                            toggle(filter)
                        } label: {
                            HStack {
                                Text(filter.label)
                                    .foregroundStyle(.primary)
                                Spacer()
                                if selectedFilters.contains(filter) {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("New Camera Profile")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { save() }
                        .disabled(!canSave)
                }
            }
        }
    }

    private var canSave: Bool {
        !deviceName.isEmpty && Double(aperture) != nil && Double(baseISO) != nil
    }

    private func toggle(_ filter: NDFilter) {
        if selectedFilters.contains(filter) {
            selectedFilters.remove(filter)
        } else {
            selectedFilters.insert(filter)
        }
    }

    private func save() {
        guard let apertureValue = Double(aperture), let isoValue = Double(baseISO) else { return }
        let profile = CameraProfile(
            deviceName: deviceName,
            lensLabel: lensLabel.isEmpty ? nil : lensLabel,
            aperture: apertureValue,
            baseISO: isoValue,
            ownedFilters: selectedFilters.sorted { $0.stops < $1.stops }
        )
        onSave(profile)
        dismiss()
    }
}
