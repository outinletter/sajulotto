import Foundation

/// 절기(12절) 시각을 태양 황경으로 기기에서 계산한다. 오차는 약 15분 이내.
public enum SolarTerms {
    static let korea: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 9 * 3600)!
        return calendar
    }()

    static func koreaDate(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int) -> Date {
        korea.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }

    /// 해당 양력 월에 드는 절입 시각 (1월 = 소한, 2월 = 입춘 …)
    static func jeol(year: Int, month: Int) -> Date {
        let target = Double((285 + 30 * (month - 1)) % 360)
        var date = koreaDate(year, month, 6, 12, 0)
        for _ in 0..<6 {
            var difference = (target - sunLongitude(date)).truncatingRemainder(dividingBy: 360)
            if difference > 180 { difference -= 360 }
            if difference < -180 { difference += 360 }
            date = date.addingTimeInterval(difference / 0.985647 * 86400)
        }
        return date
    }

    static func sunLongitude(_ date: Date) -> Double {
        // ΔT ≈ 69초 보정
        let julianDay = (date.timeIntervalSince1970 + 69) / 86400 + 2440587.5
        let t = (julianDay - 2451545) / 36525
        let radians = Double.pi / 180
        let mean = 280.46646 + 36000.76983 * t + 0.0003032 * t * t
        let anomaly = (357.52911 + 35999.05029 * t - 0.0001537 * t * t) * radians
        let center = (1.914602 - 0.004817 * t) * sin(anomaly)
            + (0.019993 - 0.000101 * t) * sin(2 * anomaly)
            + 0.000289 * sin(3 * anomaly)
        let omega = (125.04 - 1934.136 * t) * radians
        let longitude = mean + center - 0.00569 - 0.00478 * sin(omega)
        let normalized = longitude.truncatingRemainder(dividingBy: 360)
        return normalized < 0 ? normalized + 360 : normalized
    }
}

public enum LunarConverter {
    /// 음력 → 양력. 존재하지 않는 날짜(없는 윤달, 30일 등)는 nil
    @available(iOS 26, macOS 26, *)
    public static func solar(year: Int, month: Int, day: Int, leap: Bool) -> (year: Int, month: Int, day: Int)? {
        var lunar = Calendar(identifier: .dangi)
        lunar.timeZone = SolarTerms.korea.timeZone
        func parts(_ date: Date) -> (Int, Int, Bool) {
            let c = lunar.dateComponents([.month, .day], from: date)
            return (c.month!, c.day!, c.isLeapMonth ?? false)
        }
        var date = SolarTerms.koreaDate(year, 1, 19, 12, 0)
        var newYearFound = false
        for _ in 0..<430 {
            let p = parts(date)
            if p == (1, 1, false) {
                if newYearFound { break }
                newYearFound = true
            }
            if newYearFound, p == (month, day, leap) {
                let c = SolarTerms.korea.dateComponents([.year, .month, .day], from: date)
                return (c.year!, c.month!, c.day!)
            }
            date = date.addingTimeInterval(86400)
        }
        return nil
    }
}
