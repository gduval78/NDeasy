import SwiftUI

struct CPLView: View {
    @State private var headingProvider = HeadingProvider()

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                if let heading = headingProvider.heading, let location = headingProvider.location {
                    let reading = CPLCalculator.evaluate(
                        latitude: location.coordinate.latitude,
                        longitude: location.coordinate.longitude,
                        date: Date(),
                        deviceHeading: heading
                    )

                    Text(reading.effectiveness.labelKey)
                        .font(.title.bold())

                    HStack(spacing: 4) {
                        Text("Sun azimuth:")
                        Text(verbatim: "\(String(format: "%.0f", reading.sunAzimuth))°")
                        Text("·")
                        Text("Your heading:")
                        Text(verbatim: "\(String(format: "%.0f", reading.deviceHeading))°")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)

                    HStack(spacing: 4) {
                        Text("Angular difference from sun:")
                        Text(verbatim: "\(String(format: "%.0f", reading.angularDifference))°")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                } else {
                    ContentUnavailableView(
                        "Waiting for location & compass",
                        systemImage: "location",
                        description: Text("Allow location access to evaluate polarizer effectiveness.")
                    )
                }
            }
            .padding()
            .navigationTitle("Polarizer (CPL)")
            .onAppear { headingProvider.start() }
            .onDisappear { headingProvider.stop() }
        }
    }
}
