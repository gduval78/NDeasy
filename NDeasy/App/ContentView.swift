import SwiftUI

struct ContentView: View {
    @State private var profileStore = ProfileStore()

    var body: some View {
        TabView {
            NDMeasureView(profileStore: profileStore)
                .tabItem { Label("ND Meter", systemImage: "camera.aperture") }

            CPLView()
                .tabItem { Label("Polarizer", systemImage: "circle.lefthalf.filled") }

            ProfilePickerView(profileStore: profileStore)
                .tabItem { Label("Profiles", systemImage: "camera") }

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }
}
