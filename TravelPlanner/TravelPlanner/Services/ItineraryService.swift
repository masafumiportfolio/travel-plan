import Foundation
import CoreLocation

class ItineraryService {
    static let shared = ItineraryService()
    private init() {}

    func generateItinerary(
        destination: Destination,
        startDate: Date,
        numberOfDays: Int,
        travelStyle: TravelStyle
    ) async throws -> TravelPlan {
        let places = try await fetchPlaces(
            for: destination,
            totalNeeded: travelStyle.placesPerDay * numberOfDays
        )

        let clustered = clusterByProximity(places: places, days: numberOfDays, perDay: travelStyle.placesPerDay)
        let dayPlans = await buildDayPlans(clusters: clustered, startDate: startDate)

        return TravelPlan(
            id: UUID(),
            destination: destination,
            startDate: startDate,
            numberOfDays: numberOfDays,
            travelStyle: travelStyle,
            dayPlans: dayPlans,
            createdAt: Date()
        )
    }

    private func fetchPlaces(for destination: Destination, totalNeeded: Int) async throws -> [Place] {
        let queries = [
            "観光スポット tourist attraction",
            "有名な場所 famous landmark",
            "神社 寺院 shrine temple",
            "博物館 美術館 museum",
            "公園 garden park"
        ]

        var collected: [Place] = []

        for query in queries {
            if collected.count >= totalNeeded { break }
            let found = (try? await MapService.shared.searchPlaces(near: destination, query: query)) ?? []
            for place in found {
                let isDuplicate = collected.contains { existing in
                    MapService.shared.straightLineDistance(
                        from: existing.coordinate,
                        to: place.coordinate
                    ) < 150
                }
                if !isDuplicate { collected.append(place) }
                if collected.count >= totalNeeded { break }
            }
        }

        return Array(collected.prefix(totalNeeded))
    }

    private func clusterByProximity(places: [Place], days: Int, perDay: Int) -> [[Place]] {
        var remaining = places
        var clusters: [[Place]] = []

        for _ in 0..<days {
            var group: [Place] = []
            guard !remaining.isEmpty else { break }

            group.append(remaining.removeFirst())

            while group.count < perDay, !remaining.isEmpty {
                let last = group.last!
                if let nearestIndex = remaining.indices.min(by: { i, j in
                    MapService.shared.straightLineDistance(from: last.coordinate, to: remaining[i].coordinate)
                        < MapService.shared.straightLineDistance(from: last.coordinate, to: remaining[j].coordinate)
                }) {
                    group.append(remaining.remove(at: nearestIndex))
                }
            }
            clusters.append(group)
        }

        return clusters
    }

    private func buildDayPlans(clusters: [[Place]], startDate: Date) async -> [DayPlan] {
        var dayPlans: [DayPlan] = []

        for (dayIndex, places) in clusters.enumerated() {
            let date = Calendar.current.date(byAdding: .day, value: dayIndex, to: startDate) ?? startDate
            var visits: [PlaceVisit] = []

            for (placeIndex, place) in places.enumerated() {
                var travelTime: TimeInterval? = nil
                var distance: Double? = nil

                if placeIndex > 0 {
                    let prev = places[placeIndex - 1]
                    if let route = try? await MapService.shared.calculateRoute(
                        from: prev.coordinate,
                        to: place.coordinate
                    ) {
                        travelTime = route.travelTime
                        distance = route.distance
                    } else {
                        let straight = MapService.shared.straightLineDistance(
                            from: prev.coordinate,
                            to: place.coordinate
                        )
                        distance = straight
                        travelTime = (straight / 4000) * 3600 // 徒歩4km/h換算
                    }
                }

                visits.append(PlaceVisit(
                    id: UUID(),
                    place: place,
                    estimatedDuration: place.estimatedVisitDuration,
                    travelTimeFromPrevious: travelTime,
                    distanceFromPrevious: distance,
                    order: placeIndex
                ))
            }

            dayPlans.append(DayPlan(
                id: UUID(),
                date: date,
                dayNumber: dayIndex + 1,
                placeVisits: visits
            ))
        }

        return dayPlans
    }
}
