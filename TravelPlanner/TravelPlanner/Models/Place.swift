import Foundation
import CoreLocation

enum PlaceCategory: String, Codable, CaseIterable {
    case sightseeing = "観光スポット"
    case nature = "自然・公園"
    case food = "グルメ"
    case shopping = "ショッピング"
    case culture = "文化・歴史"
    case entertainment = "エンタメ"
    case museum = "博物館・美術館"

    var icon: String {
        switch self {
        case .sightseeing: return "binoculars.fill"
        case .nature: return "leaf.fill"
        case .food: return "fork.knife"
        case .shopping: return "bag.fill"
        case .culture: return "building.columns.fill"
        case .entertainment: return "star.fill"
        case .museum: return "building.2.fill"
        }
    }

    var defaultVisitDuration: TimeInterval {
        switch self {
        case .sightseeing: return 60 * 60
        case .nature: return 90 * 60
        case .food: return 60 * 60
        case .shopping: return 90 * 60
        case .culture: return 60 * 60
        case .entertainment: return 120 * 60
        case .museum: return 120 * 60
        }
    }
}

struct Place: Identifiable, Hashable, Codable {
    let id: UUID
    let name: String
    let category: PlaceCategory
    let latitude: Double
    let longitude: Double
    let address: String
    let estimatedVisitDuration: TimeInterval

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var formattedDuration: String {
        let minutes = Int(estimatedVisitDuration / 60)
        if minutes < 60 {
            return "約\(minutes)分"
        } else {
            let hours = minutes / 60
            let remaining = minutes % 60
            return remaining > 0 ? "約\(hours)時間\(remaining)分" : "約\(hours)時間"
        }
    }
}
