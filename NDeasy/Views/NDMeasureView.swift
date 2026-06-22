import SwiftUI

struct NDMeasureView: View {
    var profileStore: ProfileStore

    @State private var meter = ExposureMeter()
    @State private var fps: Double = 25
    @Environment(\.scenePhase) private var scenePhase

    private static let availableFrameRates: [Double] = [24, 25, 30, 50, 60, 100, 120, 200, 240]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    if let profile = profileStore.selectedProfile {
                        Text(profile.displayName)
                            .font(.headline)
                            .multilineTextAlignment(.center)
                    } else {
                        ContentUnavailableView(
                            "No camera profile selected",
                            systemImage: "camera",
                            description: Text("Pick a profile from the Profiles tab first.")
                        )
                    }

                    Picker("Frame rate", selection: $fps) {
                        ForEach(Self.availableFrameRates, id: \.self) { rate in
                            Text("\(Int(rate)) fps").tag(rate)
                        }
                    }
                    .pickerStyle(.menu)
                    .disabled(profileStore.selectedProfile == nil)

                    statusView

                    Button(action: toggleMeasuring) {
                        if isMeasuring {
                            Text("Stop")
                        } else {
                            Text("Point at the scene and measure")
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(profileStore.selectedProfile == nil)
                }
                .padding()
            }
            .navigationTitle("ND Meter")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onDisappear { meter.stop() }
        .onChange(of: scenePhase) { _, newPhase in
            // iOS kills the app (signal 9 / Fig capture errors) if it holds the
            // camera session open while not in the foreground — release it eagerly.
            if newPhase != .active {
                meter.stop()
            }
        }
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
                    recommendation: NDCalculator.recommend(profile: profile, sceneEV: exposure.sceneEV, fps: fps),
                    exposure: exposure,
                    profile: profile,
                    fps: fps
                )
            }
        case .failed(let message):
            Text(message)
                .foregroundStyle(.red)
        }
    }
}
