import SwiftUI

struct NDMeasureView: View {
    var profileStore: ProfileStore

    @State private var meter = ExposureMeter()
    @State private var fps: Double = 25

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                if let profile = profileStore.selectedProfile {
                    Text(profile.displayName)
                        .font(.headline)
                } else {
                    ContentUnavailableView(
                        "No camera profile selected",
                        systemImage: "camera",
                        description: Text("Pick a profile from the Profiles tab first.")
                    )
                }

                Picker("Frame rate", selection: $fps) {
                    Text("24 fps").tag(24.0)
                    Text("25 fps").tag(25.0)
                    Text("30 fps").tag(30.0)
                    Text("50 fps").tag(50.0)
                    Text("60 fps").tag(60.0)
                }
                .pickerStyle(.segmented)
                .disabled(profileStore.selectedProfile == nil)

                statusView

                Button(action: toggleMeasuring) {
                    Text(isMeasuring ? "Stop" : "Point at the scene and measure")
                }
                .buttonStyle(.borderedProminent)
                .disabled(profileStore.selectedProfile == nil)
            }
            .padding()
            .navigationTitle("ND Meter")
        }
        .onDisappear { meter.stop() }
    }

    private var isMeasuring: Bool {
        switch meter.state {
        case .idle, .failed: return false
        default: return true
        }
    }

    private func toggleMeasuring() {
        if isMeasuring {
            meter.stop()
        } else {
            meter.start()
        }
    }

    @ViewBuilder
    private var statusView: some View {
        switch meter.state {
        case .idle:
            Text("Ready to measure.")
                .foregroundStyle(.secondary)
        case .configuring:
            ProgressView("Configuring camera…")
        case .stabilizing:
            ProgressView("Stabilizing exposure…")
        case .ready(let exposure):
            if let profile = profileStore.selectedProfile {
                NDResultView(
                    recommendation: NDCalculator.recommend(profile: profile, sceneEV: exposure.sceneEV, fps: fps)
                )
            }
        case .failed(let message):
            Text(message)
                .foregroundStyle(.red)
        }
    }
}
