import Foundation

enum NDCalculator {
    static func sceneEV(aperture: Double, exposureSeconds: Double, iso: Double) -> Double {
        log2(pow(aperture, 2) / exposureSeconds) - log2(iso / 100)
    }

    static func targetShutterSeconds(fps: Double) -> Double {
        1 / (2 * fps)
    }

    static func targetEV(profile: CameraProfile, fps: Double) -> Double {
        let shutter = targetShutterSeconds(fps: fps)
        return sceneEV(aperture: profile.aperture, exposureSeconds: shutter, iso: profile.baseISO)
    }

    /// Stops of ND needed to bring the scene EV down to the target EV.
    static func stopsNeeded(sceneEV: Double, targetEV: Double) -> Double {
        max(0, sceneEV - targetEV)
    }

    struct Recommendation {
        var filter: NDFilter?
        var stopsNeeded: Double
        var resultingShutterSeconds: Double
    }

    /// Recommends the closest owned filter to the stops needed, and the actual
    /// shutter speed obtained when that filter is mounted (rather than the ideal 180°-rule speed).
    static func recommend(
        profile: CameraProfile,
        sceneEV: Double,
        fps: Double,
        cplStopsLoss: Double = 0
    ) -> Recommendation {
        let target = targetEV(profile: profile, fps: fps)
        let needed = stopsNeeded(sceneEV: sceneEV, targetEV: target) - cplStopsLoss

        guard needed > 0 else {
            return Recommendation(filter: nil, stopsNeeded: 0, resultingShutterSeconds: targetShutterSeconds(fps: fps))
        }

        let closest = profile.ownedFilters.min { lhs, rhs in
            abs(lhs.stops - needed) < abs(rhs.stops - needed)
        }

        let appliedStops = closest?.stops ?? 0
        let evWithFilter = sceneEV - appliedStops - cplStopsLoss
        let isoFactor: Double = profile.baseISO / 100
        let exposureFactor: Double = pow(2, evWithFilter) * isoFactor
        let apertureSquared: Double = pow(profile.aperture, 2)
        let resultingShutter: Double = apertureSquared / exposureFactor

        return Recommendation(
            filter: closest,
            stopsNeeded: needed,
            resultingShutterSeconds: resultingShutter
        )
    }
}
