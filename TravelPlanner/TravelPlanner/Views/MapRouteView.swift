import SwiftUI
import MapKit

struct MapRouteView: View {
    let placeVisits: [PlaceVisit]

    @State private var position: MapCameraPosition = .automatic

    var body: some View {
        Map(position: $position) {
            ForEach(placeVisits) { visit in
                Annotation("", coordinate: visit.place.coordinate) {
                    ZStack {
                        Circle()
                            .fill(visit.place.category.color)
                            .frame(width: 32, height: 32)
                            .shadow(radius: 3)
                        Text("\(visit.order + 1)")
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                    }
                }
            }

            if placeVisits.count > 1 {
                MapPolyline(coordinates: placeVisits.map(\.place.coordinate))
                    .stroke(.blue.opacity(0.6), lineWidth: 2)
            }
        }
        .onAppear { fitCamera() }
    }

    private func fitCamera() {
        guard !placeVisits.isEmpty else { return }
        let coords = placeVisits.map(\.place.coordinate)

        if coords.count == 1 {
            position = .region(MKCoordinateRegion(
                center: coords[0],
                latitudinalMeters: 1000,
                longitudinalMeters: 1000
            ))
            return
        }

        let minLat = coords.map(\.latitude).min()!
        let maxLat = coords.map(\.latitude).max()!
        let minLon = coords.map(\.longitude).min()!
        let maxLon = coords.map(\.longitude).max()!
        let center = CLLocationCoordinate2D(
            latitude: (minLat + maxLat) / 2,
            longitude: (minLon + maxLon) / 2
        )
        let span = MKCoordinateSpan(
            latitudeDelta: max((maxLat - minLat) * 1.6, 0.008),
            longitudeDelta: max((maxLon - minLon) * 1.6, 0.008)
        )
        position = .region(MKCoordinateRegion(center: center, span: span))
    }
}
