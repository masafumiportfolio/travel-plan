import Foundation
import MapKit
import CoreLocation

class MapService {
    static let shared = MapService()
    private init() {}

    func searchPlaces(near destination: Destination, query: String) async throws -> [Place] {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        request.region = MKCoordinateRegion(
            center: destination.coordinate,
            latitudinalMeters: 25000,
            longitudinalMeters: 25000
        )

        let response = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<MKLocalSearch.Response, Error>) in
            MKLocalSearch(request: request).start { response, error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else if let response = response {
                    continuation.resume(returning: response)
                } else {
                    continuation.resume(throwing: MapServiceError.searchFailed)
                }
            }
        }

        return response.mapItems.prefix(10).compactMap { item -> Place? in
            guard let name = item.name,
                  let location = item.placemark.location else { return nil }
            let category = categorize(item: item)
            return Place(
                id: UUID(),
                name: name,
                category: category,
                latitude: location.coordinate.latitude,
                longitude: location.coordinate.longitude,
                address: [item.placemark.thoroughfare, item.placemark.locality]
                    .compactMap { $0 }.joined(separator: " "),
                estimatedVisitDuration: category.defaultVisitDuration
            )
        }
    }

    func calculateRoute(
        from origin: CLLocationCoordinate2D,
        to dest: CLLocationCoordinate2D
    ) async throws -> (distance: Double, travelTime: TimeInterval) {
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: origin))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: dest))
        request.transportType = .walking

        let response = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<MKDirections.Response, Error>) in
            MKDirections(request: request).calculate { response, error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else if let response = response {
                    continuation.resume(returning: response)
                } else {
                    continuation.resume(throwing: MapServiceError.noRouteFound)
                }
            }
        }

        guard let route = response.routes.first else { throw MapServiceError.noRouteFound }
        return (route.distance, route.expectedTravelTime)
    }

    func straightLineDistance(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D) -> Double {
        CLLocation(latitude: from.latitude, longitude: from.longitude)
            .distance(from: CLLocation(latitude: to.latitude, longitude: to.longitude))
    }

    private func categorize(item: MKMapItem) -> PlaceCategory {
        guard let cat = item.pointOfInterestCategory else { return .sightseeing }
        switch cat {
        case .restaurant, .cafe, .bakery, .foodMarket:
            return .food
        case .museum:
            return .museum
        case .park, .nationalPark, .beach, .marina:
            return .nature
        case .theater, .movieTheater, .amusementPark:
            return .entertainment
        case .store:
            return .shopping
        default:
            return cat == .landmark ? .culture : .sightseeing
        }
    }

    enum MapServiceError: LocalizedError {
        case searchFailed
        case noRouteFound

        var errorDescription: String? {
            switch self {
            case .searchFailed: return "検索に失敗しました"
            case .noRouteFound: return "ルートが見つかりませんでした"
            }
        }
    }
}
