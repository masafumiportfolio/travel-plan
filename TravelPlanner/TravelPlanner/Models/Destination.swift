import Foundation
import CoreLocation

struct Destination: Identifiable, Hashable, Codable {
    let id: UUID
    let name: String
    let country: String
    let latitude: Double
    let longitude: Double

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    static let popular: [Destination] = [
        Destination(id: UUID(), name: "東京", country: "日本", latitude: 35.6762, longitude: 139.6503),
        Destination(id: UUID(), name: "大阪", country: "日本", latitude: 34.6937, longitude: 135.5023),
        Destination(id: UUID(), name: "京都", country: "日本", latitude: 35.0116, longitude: 135.7681),
        Destination(id: UUID(), name: "札幌", country: "日本", latitude: 43.0621, longitude: 141.3544),
        Destination(id: UUID(), name: "福岡", country: "日本", latitude: 33.5904, longitude: 130.4017),
        Destination(id: UUID(), name: "沖縄", country: "日本", latitude: 26.2124, longitude: 127.6809),
        Destination(id: UUID(), name: "Paris", country: "フランス", latitude: 48.8566, longitude: 2.3522),
        Destination(id: UUID(), name: "New York", country: "アメリカ", latitude: 40.7128, longitude: -74.0060),
        Destination(id: UUID(), name: "London", country: "イギリス", latitude: 51.5074, longitude: -0.1278),
        Destination(id: UUID(), name: "Bangkok", country: "タイ", latitude: 13.7563, longitude: 100.5018),
        Destination(id: UUID(), name: "Singapore", country: "シンガポール", latitude: 1.3521, longitude: 103.8198),
        Destination(id: UUID(), name: "Roma", country: "イタリア", latitude: 41.9028, longitude: 12.4964),
    ]
}
