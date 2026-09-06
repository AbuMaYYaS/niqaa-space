import Foundation

public enum PrayerName: String, CaseIterable, Identifiable, Sendable {
    case fajr
    case sunrise
    case dhuhr
    case asr
    case maghrib
    case isha

    public var id: String { rawValue }
}

public struct PrayerCity: Identifiable, Sendable, Equatable {
    public let id: String
    public let nameAr: String
    public let nameEn: String
    public let latitude: Double
    public let longitude: Double
    public let timeZoneOffset: Double

    public static let all: [PrayerCity] = [
        PrayerCity(id: "makkah", nameAr: "مكة المكرمة", nameEn: "Makkah", latitude: 21.4225, longitude: 39.8262, timeZoneOffset: 3.0),
        PrayerCity(id: "madinah", nameAr: "المدينة المنورة", nameEn: "Madinah", latitude: 24.4672, longitude: 39.6111, timeZoneOffset: 3.0),
        PrayerCity(id: "riyadh", nameAr: "الرياض", nameEn: "Riyadh", latitude: 24.7136, longitude: 46.6753, timeZoneOffset: 3.0),
        PrayerCity(id: "jeddah", nameAr: "جدة", nameEn: "Jeddah", latitude: 21.5433, longitude: 39.1728, timeZoneOffset: 3.0),
        PrayerCity(id: "dammam", nameAr: "الدمام", nameEn: "Dammam", latitude: 26.4207, longitude: 50.0888, timeZoneOffset: 3.0),
        PrayerCity(id: "cairo", nameAr: "القاهرة", nameEn: "Cairo", latitude: 30.0444, longitude: 31.2357, timeZoneOffset: 2.0),
        PrayerCity(id: "dubai", nameAr: "دبي", nameEn: "Dubai", latitude: 25.2048, longitude: 55.2708, timeZoneOffset: 4.0),
        PrayerCity(id: "kuwait", nameAr: "الكويت", nameEn: "Kuwait City", latitude: 29.3759, longitude: 47.9774, timeZoneOffset: 3.0),
        PrayerCity(id: "doha", nameAr: "الدوحة", nameEn: "Doha", latitude: 25.2854, longitude: 51.5310, timeZoneOffset: 3.0),
        PrayerCity(id: "muscat", nameAr: "مسقط", nameEn: "Muscat", latitude: 23.5880, longitude: 58.3829, timeZoneOffset: 4.0),
        PrayerCity(id: "manama", nameAr: "المنامة", nameEn: "Manama", latitude: 26.2285, longitude: 50.5860, timeZoneOffset: 3.0),
        PrayerCity(id: "amman", nameAr: "عمّان", nameEn: "Amman", latitude: 31.9454, longitude: 35.9284, timeZoneOffset: 3.0),
        PrayerCity(id: "istanbul", nameAr: "إسطنبول", nameEn: "Istanbul", latitude: 41.0082, longitude: 28.9784, timeZoneOffset: 3.0),
        PrayerCity(id: "london", nameAr: "لندن", nameEn: "London", latitude: 51.5074, longitude: -0.1278, timeZoneOffset: 0.0),
        PrayerCity(id: "newyork", nameAr: "نيويورك", nameEn: "New York", latitude: 40.7128, longitude: -74.0060, timeZoneOffset: -5.0)
    ]

    public static func city(byId id: String) -> PrayerCity {
        all.first { $0.id == id } ?? all[2] // default Riyadh
    }
}

public struct PrayerDayTimes: Sendable {
    public let fajr: Date
    public let sunrise: Date
    public let dhuhr: Date
    public let asr: Date
    public let maghrib: Date
    public let isha: Date

    public func time(for prayer: PrayerName) -> Date {
        switch prayer {
        case .fajr: fajr
        case .sunrise: sunrise
        case .dhuhr: dhuhr
        case .asr: asr
        case .maghrib: maghrib
        case .isha: isha
        }
    }
}

public enum PrayerTimesEngine {
    public static func calculate(for city: PrayerCity, date: Date = Date()) -> PrayerDayTimes {
        let cal = Calendar(identifier: .gregorian)
        let dayOfYear = Double(cal.ordinality(of: .day, in: .year, for: date) ?? 1)

        let b = 2.0 * .pi * (dayOfYear - 81.0) / 365.0
        let eot = 9.87 * sin(2 * b) - 7.53 * cos(b) - 1.5 * sin(b) // equation of time
        let declination = 23.45 * sin(2.0 * .pi * (284.0 + dayOfYear) / 365.0) * (.pi / 180.0)
        let latRad = city.latitude * (.pi / 180.0)

        let solarNoonHours = 12.0 + (4.0 * ((city.timeZoneOffset * 15.0) - city.longitude) - eot) / 60.0

        func hourAngle(altitudeDeg: Double) -> Double {
            let altRad = altitudeDeg * (.pi / 180.0)
            let cosHA = (sin(altRad) - sin(latRad) * sin(declination)) / (cos(latRad) * cos(declination))
            if cosHA < -1.0 { return 12.0 }
            if cosHA > 1.0 { return 0.0 }
            return acos(cosHA) * (180.0 / .pi) / 15.0
        }

        let fajrHA = hourAngle(altitudeDeg: -18.5)
        let sunriseHA = hourAngle(altitudeDeg: -0.833)

        let asrAltRad = atan(1.0 / (1.0 + tan(abs(latRad - declination))))
        let asrHA = hourAngle(altitudeDeg: asrAltRad * (180.0 / .pi))

        let fajrH = solarNoonHours - fajrHA
        let sunriseH = solarNoonHours - sunriseHA
        let dhuhrH = solarNoonHours
        let asrH = solarNoonHours + asrHA
        let maghribH = solarNoonHours + sunriseHA
        let ishaH = maghribH + 1.5 // Umm Al Qura 90 min

        func makeDate(hoursDouble: Double) -> Date {
            var norm = hoursDouble.truncatingRemainder(dividingBy: 24.0)
            if norm < 0 { norm += 24.0 }
            let h = Int(norm)
            let m = Int((norm - Double(h)) * 60.0)

            var comps = cal.dateComponents([.year, .month, .day], from: date)
            comps.hour = h
            comps.minute = m
            comps.second = 0
            return cal.date(from: comps) ?? date
        }

        return PrayerDayTimes(
            fajr: makeDate(hoursDouble: fajrH),
            sunrise: makeDate(hoursDouble: sunriseH),
            dhuhr: makeDate(hoursDouble: dhuhrH),
            asr: makeDate(hoursDouble: asrH),
            maghrib: makeDate(hoursDouble: maghribH),
            isha: makeDate(hoursDouble: ishaH)
        )
    }

    public static func nextPrayer(for city: PrayerCity, at date: Date = Date()) -> (prayer: PrayerName, time: Date, timeRemaining: TimeInterval)? {
        let times = calculate(for: city, date: date)
        let prayers: [PrayerName] = [.fajr, .sunrise, .dhuhr, .asr, .maghrib, .isha]

        for p in prayers {
            let pTime = times.time(for: p)
            if pTime > date {
                return (prayer: p, time: pTime, timeRemaining: pTime.timeIntervalSince(date))
            }
        }

        // If after Isha, next is tomorrow's Fajr
        let cal = Calendar(identifier: .gregorian)
        if let tomorrow = cal.date(byAdding: .day, value: 1, to: date) {
            let tomorrowTimes = calculate(for: city, date: tomorrow)
            return (prayer: .fajr, time: tomorrowTimes.fajr, timeRemaining: tomorrowTimes.fajr.timeIntervalSince(date))
        }

        return nil
    }
}
