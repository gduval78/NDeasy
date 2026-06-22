import SwiftUI

struct NDResultView: View {
    var recommendation: NDCalculator.Recommendation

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
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}
