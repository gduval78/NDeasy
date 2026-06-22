import Foundation
import SwiftUI

enum CPLCalculator {
    enum Effectiveness: String {
        case strong
        case moderate
        case weak
        case none

        // LocalizedStringKey (not String(localized:)) so SwiftUI Text picks up the
        // app's language override via .environment(\.locale, ...) — see LanguageManager.
        var labelKey: LocalizedStringKey {
            switch self {
            case .strong: "Strong effect"
            case .moderate: "Moderate effect"
            case .weak: "Weak effect"
            case .none: "No effect"
            }
        }
    }

    struct Reading {
        var sunAzimuth: Double
        var sunElevation: Double
        var deviceHeading: Double
        var angularDifference: Double
        var effectiveness: Effectiveness
        var lightLossStops: Double
    }

    /// Light loss from a CPL filter, used to adjust the ND calculation when both are stacked.
    static let lightLossStops: Double = 1.3

    static func evaluate(latitude: Double, longitude: Double, date: Date, deviceHeading: Double) -> Reading {
        let sunPosition = SolarCalculator.position(latitude: latitude, longitude: longitude, date: date)

        var diff = abs(sunPosition.azimuth - deviceHeading).truncatingRemainder(dividingBy: 360)
        if diff > 180 {
            diff = 360 - diff
        }

        // Maximum polarizing effect occurs at 90° from the sun; minimal facing toward/away from it.
        let distanceFrom90 = abs(diff - 90)

        let effectiveness: Effectiveness
        switch distanceFrom90 {
        case 0...20:
            effectiveness = .strong
        case 21...45:
            effectiveness = .moderate
        case 46...75:
            effectiveness = .weak
        default:
            effectiveness = .none
        }

        return Reading(
            sunAzimuth: sunPosition.azimuth,
            sunElevation: sunPosition.elevation,
            deviceHeading: deviceHeading,
            angularDifference: diff,
            effectiveness: effectiveness,
            lightLossStops: lightLossStops
        )
    }
}
