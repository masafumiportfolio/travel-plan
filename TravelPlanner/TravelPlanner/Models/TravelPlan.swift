import Foundation

enum TravelStyle: String, Codable, CaseIterable {
    case relaxed = "のんびり"
    case moderate = "標準"
    case intense = "アクティブ"

    var placesPerDay: Int {
        switch self {
        case .relaxed: return 3
        case .moderate: return 5
        case .intense: return 7
        }
    }

    var description: String {
        switch self {
        case .relaxed: return "1日3ヶ所、ゆっくり観光"
        case .moderate: return "1日5ヶ所、バランス良く観光"
        case .intense: return "1日7ヶ所、精力的に観光"
        }
    }

    var emoji: String {
        switch self {
        case .relaxed: return "🌴"
        case .moderate: return "🚶"
        case .intense: return "🏃"
        }
    }
}

struct PlaceVisit: Identifiable, Codable {
    let id: UUID
    var place: Place
    var estimatedDuration: TimeInterval
    var travelTimeFromPrevious: TimeInterval?
    var distanceFromPrevious: Double?
    var order: Int

    var formattedTravelTime: String? {
        guard let time = travelTimeFromPrevious, time > 0 else { return nil }
        let minutes = Int(time / 60)
        if minutes < 60 { return "\(minutes)分" }
        let hours = minutes / 60
        let remaining = minutes % 60
        return remaining > 0 ? "\(hours)時間\(remaining)分" : "\(hours)時間"
    }

    var formattedDistance: String? {
        guard let d = distanceFromPrevious, d > 0 else { return nil }
        return d < 1000 ? String(format: "%.0fm", d) : String(format: "%.1fkm", d / 1000)
    }
}

struct DayPlan: Identifiable, Codable {
    let id: UUID
    var date: Date
    var dayNumber: Int
    var placeVisits: [PlaceVisit]

    var totalTravelTime: TimeInterval {
        placeVisits.compactMap(\.travelTimeFromPrevious).reduce(0, +)
    }

    var totalDistance: Double {
        placeVisits.compactMap(\.distanceFromPrevious).reduce(0, +)
    }

    var formattedTotalDistance: String {
        let d = totalDistance
        return d < 1000 ? String(format: "%.0fm", d) : String(format: "%.1fkm", d / 1000)
    }

    var formattedTotalTravelTime: String {
        let minutes = Int(totalTravelTime / 60)
        if minutes < 60 { return "\(minutes)分" }
        let hours = minutes / 60
        let remaining = minutes % 60
        return remaining > 0 ? "\(hours)時間\(remaining)分" : "\(hours)時間"
    }
}

struct TravelPlan: Identifiable, Codable {
    let id: UUID
    var destination: Destination
    var startDate: Date
    var numberOfDays: Int
    var travelStyle: TravelStyle
    var dayPlans: [DayPlan]
    var createdAt: Date

    var endDate: Date {
        Calendar.current.date(byAdding: .day, value: numberOfDays - 1, to: startDate) ?? startDate
    }
}
