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
        var theoreticalFilter: NDFilter?
        var stopsNeeded: Double
        var resultingShutterSeconds: Double
        var sceneEV: Double
        var targetEV: Double
        var targetShutterSeconds: Double
    }

    /// Picks the filter from `candidates` closest to `needed`, but only if it beats
    /// "no filter" — a small overexposure relative to the 180° target can be a better
    /// outcome than overshooting with a filter that removes far more light than needed.
    private static func bestFilter(from candidates: [NDFilter], needed: Double) -> NDFilter? {
        let closest = candidates.min { lhs, rhs in
            abs(lhs.stops - needed) < abs(rhs.stops - needed)
        }
        let noFilterDeviation = needed
        let closestDeviation = closest.map { abs($0.stops - needed) } ?? Double.infinity
        return closestDeviation < noFilterDeviation ? closest : nil
    }

    /// Recommends the closest owned filter to the stops needed (plus the closest
    /// theoretical ND filter on the ND2…ND1024 scale, regardless of ownership), and the
    /// actual shutter speed obtained when the owned filter is mounted (rather than the
    /// ideal 180°-rule speed).
    static func recommend(
        profile: CameraProfile,
        sceneEV: Double,
        fps: Double,
        cplStopsLoss: Double = 0
    ) -> Recommendation {
        let target = targetEV(profile: profile, fps: fps)
        let targetShutter = targetShutterSeconds(fps: fps)
        let needed = stopsNeeded(sceneEV: sceneEV, targetEV: target) - cplStopsLoss

        guard needed > 0 else {
            return Recommendation(
                filter: nil,
                theoreticalFilter: nil,
                stopsNeeded: 0,
                resultingShutterSeconds: targetShutter,
                sceneEV: sceneEV,
                targetEV: target,
                targetShutterSeconds: targetShutter
            )
        }

        let chosen = bestFilter(from: profile.ownedFilters, needed: needed)
        let theoretical = bestFilter(from: NDFilter.theoreticalScale, needed: needed)

        let appliedStops = chosen?.stops ?? 0
        let evWithFilter = sceneEV - appliedStops - cplStopsLoss
        let isoFactor: Double = profile.baseISO / 100
        let exposureFactor: Double = pow(2, evWithFilter) * isoFactor
        let apertureSquared: Double = pow(profile.aperture, 2)
        let resultingShutter: Double = apertureSquared / exposureFactor

        return Recommendation(
            filter: chosen,
            theoreticalFilter: theoretical,
            stopsNeeded: needed,
            resultingShutterSeconds: resultingShutter,
            sceneEV: sceneEV,
            targetEV: target,
            targetShutterSeconds: targetShutter
        )
    }
}
