import SwiftUI

struct ProfileEditView: View {
    var profile: CameraProfile?
    var onSave: (CameraProfile) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var deviceName: String
    @State private var lensLabel: String
    @State private var aperture: String
    @State private var baseISO: String
    @State private var selectedFilters: Set<NDFilter>

    private let availableFilters: [NDFilter] = NDFilter.theoreticalScale

    init(profile: CameraProfile? = nil, onSave: @escaping (CameraProfile) -> Void) {
        self.profile = profile
        self.onSave = onSave
        _deviceName = State(initialValue: profile?.deviceName ?? "")
        _lensLabel = State(initialValue: profile?.lensLabel ?? "")
        _aperture = State(initialValue: profile.map { String($0.aperture) } ?? "")
        _baseISO = State(initialValue: profile.map { String($0.baseISO) } ?? "100")
        _selectedFilters = State(initialValue: Set(profile?.ownedFilters ?? []))
    }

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
            .navigationTitle(profile == nil ? Text("New Camera Profile") : Text("Edit Camera"))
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
        let updated = CameraProfile(
            id: profile?.id ?? UUID(),
            deviceName: deviceName,
            lensLabel: lensLabel.isEmpty ? nil : lensLabel,
            aperture: apertureValue,
            baseISO: isoValue,
            ownedFilters: selectedFilters.sorted { $0.stops < $1.stops }
        )
        onSave(updated)
        dismiss()
    }
}
