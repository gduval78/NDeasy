import SwiftUI

struct NDResultView: View {
    var recommendation: NDCalculator.Recommendation
    var exposure: ExposureMeter.SceneExposure
    var profile: CameraProfile
    var fps: Double

    var body: some View {
        VStack(spacing: 12) {
            if let filter = recommendation.filter {
                Text(filter.label)
                    .font(.system(size: 48, weight: .bold))
            } else {
                Text("No filter needed")
                    .font(.title2.bold())
            }

            Text("Resulting shutter speed: 1/\(Int(1 / recommendation.resultingShutterSeconds)) s")
                .foregroundStyle(.secondary)

            if recommendation.stopsNeeded > 0 {
                Text("\(recommendation.stopsNeeded, specifier: "%.1f") stops needed")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            if let theoretical = recommendation.theoreticalFilter {
                Text("Ideal theoretical filter: \(theoretical.label)")
                    .font(.caption.bold())
                    .foregroundStyle(.blue)
            }

            debugSection
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var debugSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Divider()

            Text("Light measurement (iPhone)")
                .font(.caption.bold())
            row("ISO", String(format: "%.0f", exposure.iso))
            row("Shutter", "1/\(Int(1 / exposure.exposureDuration.seconds)) s (\(String(format: "%.4f", exposure.exposureDuration.seconds)) s)")
            row("iPhone aperture", "f/\(String(format: "%.1f", exposure.aperture))")

            Text("Formula")
                .font(.caption.bold())
                .padding(.top, 4)
            Text("EV = log2(N²/t) − log2(ISO/100)")
                .font(.caption.monospaced())
                .foregroundStyle(.secondary)

            Text("Camera profile constants — \(profile.displayName)")
                .font(.caption.bold())
                .padding(.top, 4)
            row("Aperture (N)", "f/\(String(format: "%.1f", profile.aperture))")
            row("Base ISO", String(format: "%.0f", profile.baseISO))
            row("Target fps", String(format: "%.0f", fps))
            row("Target shutter (180°)", "1/\(Int(1 / recommendation.targetShutterSeconds)) s")

            Text("Result")
                .font(.caption.bold())
                .padding(.top, 4)
            row("Scene EV", String(format: "%.2f", recommendation.sceneEV))
            row("Target EV", String(format: "%.2f", recommendation.targetEV))
            row("Stops needed", String(format: "%.2f", recommendation.stopsNeeded))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 4)
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .monospacedDigit()
        }
        .font(.caption)
    }
}
