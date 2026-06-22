import Foundation

enum SolarCalculator {
    struct Position {
        var azimuth: Double   // degrees, 0 = north, clockwise
        var elevation: Double // degrees above horizon
    }

    /// Standard low-precision solar position algorithm (NOAA/Meeus simplified).
    static func position(latitude: Double, longitude: Double, date: Date) -> Position {
        let julianDay = julianDay(for: date)
        let julianCentury = (julianDay - 2451545.0) / 36525.0

        let geomMeanLongSun = normalizedDegrees(280.46646 + julianCentury * (36000.76983 + julianCentury * 0.0003032))
        let geomMeanAnomalySun = 357.52911 + julianCentury * (35999.05029 - 0.0001537 * julianCentury)
        let eccentEarthOrbit = 0.016708634 - julianCentury * (0.000042037 + 0.0000001267 * julianCentury)

        let sunEqOfCenter = sin(radians(geomMeanAnomalySun)) * (1.914602 - julianCentury * (0.004817 + 0.000014 * julianCentury))
            + sin(radians(2 * geomMeanAnomalySun)) * (0.019993 - 0.000101 * julianCentury)
            + sin(radians(3 * geomMeanAnomalySun)) * 0.000289

        let sunTrueLong = geomMeanLongSun + sunEqOfCenter
        let sunAppLong = sunTrueLong - 0.00569 - 0.00478 * sin(radians(125.04 - 1934.136 * julianCentury))

        let meanObliqEcliptic = 23.0 + (26.0 + (21.448 - julianCentury * (46.815 + julianCentury * (0.00059 - julianCentury * 0.001813))) / 60.0) / 60.0
        let obliqCorr = meanObliqEcliptic + 0.00256 * cos(radians(125.04 - 1934.136 * julianCentury))

        let sunDeclination = degrees(asin(sin(radians(obliqCorr)) * sin(radians(sunAppLong))))

        let varY = tan(radians(obliqCorr / 2)) * tan(radians(obliqCorr / 2))
        let eqOfTime = 4 * degrees(
            varY * sin(2 * radians(geomMeanLongSun))
            - 2 * eccentEarthOrbit * sin(radians(geomMeanAnomalySun))
            + 4 * eccentEarthOrbit * varY * sin(radians(geomMeanAnomalySun)) * cos(2 * radians(geomMeanLongSun))
            - 0.5 * varY * varY * sin(4 * radians(geomMeanLongSun))
            - 1.25 * eccentEarthOrbit * eccentEarthOrbit * sin(2 * radians(geomMeanAnomalySun))
        )

        let calendar = Calendar(identifier: .gregorian)
        let utc = TimeZone(identifier: "UTC")!
        var cal = calendar
        cal.timeZone = utc
        let components = cal.dateComponents([.hour, .minute, .second], from: date)
        let minutesPastMidnight = Double(components.hour ?? 0) * 60 + Double(components.minute ?? 0) + Double(components.second ?? 0) / 60

        let trueSolarTime = (minutesPastMidnight + eqOfTime + 4 * longitude).truncatingRemainder(dividingBy: 1440)
        let hourAngle = trueSolarTime / 4 < 0 ? trueSolarTime / 4 + 180 : trueSolarTime / 4 - 180

        let latRad = radians(latitude)
        let declRad = radians(sunDeclination)
        let hourAngleRad = radians(hourAngle)

        let zenith = degrees(acos(
            sin(latRad) * sin(declRad) + cos(latRad) * cos(declRad) * cos(hourAngleRad)
        ))
        let elevation = 90 - zenith

        let azimuthRad = acos(
            (sin(latRad) * cos(radians(zenith)) - sin(declRad)) / (cos(latRad) * sin(radians(zenith)))
        )
        var azimuth = degrees(azimuthRad)
        if hourAngle > 0 {
            azimuth = normalizedDegrees(azimuth + 180)
        } else {
            azimuth = normalizedDegrees(540 - azimuth)
        }

        return Position(azimuth: azimuth, elevation: elevation)
    }

    private static func julianDay(for date: Date) -> Double {
        date.timeIntervalSince1970 / 86400.0 + 2440587.5
    }

    private static func radians(_ degrees: Double) -> Double { degrees * .pi / 180 }
    private static func degrees(_ radians: Double) -> Double { radians * 180 / .pi }
    private static func normalizedDegrees(_ value: Double) -> Double {
        let result = value.truncatingRemainder(dividingBy: 360)
        return result < 0 ? result + 360 : result
    }
}
