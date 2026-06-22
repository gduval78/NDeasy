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

                    Text(reading.effectiveness.rawValue)
                        .font(.title.bold())

                    Text("Sun azimuth: \(reading.sunAzimuth, specifier: "%.0f")°  ·  Your heading: \(reading.deviceHeading, specifier: "%.0f")°")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text("Angular difference from sun: \(reading.angularDifference, specifier: "%.0f")°")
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
