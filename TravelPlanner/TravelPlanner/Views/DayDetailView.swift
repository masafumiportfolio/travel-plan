import SwiftUI

struct DayDetailView: View {
    let day: DayPlan
    @Environment(\.dismiss) private var dismiss

    private var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "M月d日(EEEE)"
        f.locale = Locale(identifier: "ja_JP")
        return f.string(from: day.date)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    MapRouteView(placeVisits: day.placeVisits)
                        .frame(height: 260)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal)

                    HStack(spacing: 0) {
                        StatView(
                            icon: "mappin.circle.fill",
                            value: "\(day.placeVisits.count)ヶ所",
                            label: "観光地",
                            color: .blue
                        )
                        Divider().frame(height: 44)
                        StatView(
                            icon: "map.fill",
                            value: day.formattedTotalDistance,
                            label: "合計距離",
                            color: .green
                        )
                        Divider().frame(height: 44)
                        StatView(
                            icon: "figure.walk",
                            value: day.placeVisits.count > 1 ? day.formattedTotalTravelTime : "-",
                            label: "移動時間",
                            color: .orange
                        )
                    }
                    .padding(.vertical, 12)
                    .background(.background)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .shadow(color: .black.opacity(0.06), radius: 6, y: 2)
                    .padding(.horizontal)

                    VStack(spacing: 0) {
                        ForEach(Array(day.placeVisits.enumerated()), id: \.element.id) { index, visit in
                            DetailedPlaceRow(visit: visit)
                            if index < day.placeVisits.count - 1 {
                                Divider().padding(.leading, 56)
                            }
                        }
                    }
                    .background(.background)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(color: .black.opacity(0.06), radius: 6, y: 2)
                    .padding(.horizontal)
                }
                .padding(.bottom)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Day \(day.dayNumber)  \(dateString)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("閉じる") { dismiss() }
                }
            }
        }
    }
}

struct DetailedPlaceRow: View {
    let visit: PlaceVisit

    var body: some View {
        VStack(spacing: 0) {
            if let time = visit.formattedTravelTime {
                HStack(spacing: 6) {
                    Spacer().frame(width: 56)
                    Image(systemName: "arrow.down")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text("徒歩 \(time)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if let dist = visit.formattedDistance {
                        Text("(\(dist))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding(.vertical, 6)
            }

            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(visit.place.category.color.opacity(0.15))
                        .frame(width: 44, height: 44)
                    Image(systemName: visit.place.category.icon)
                        .foregroundStyle(visit.place.category.color)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(visit.place.name)
                        .font(.headline)
                        .lineLimit(2)

                    HStack(spacing: 8) {
                        Label(visit.place.category.rawValue, systemImage: visit.place.category.icon)
                            .font(.caption)
                            .foregroundStyle(visit.place.category.color)
                        Text("·")
                            .foregroundStyle(.secondary)
                        Text(visit.place.formattedDuration)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    if !visit.place.address.isEmpty {
                        Text(visit.place.address)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }

                Spacer()

                Text("\(visit.order + 1)")
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                    .frame(width: 26, height: 26)
                    .background(visit.place.category.color)
                    .clipShape(Circle())
            }
            .padding(.horizontal)
            .padding(.bottom, 12)
            .padding(.top, visit.travelTimeFromPrevious == nil ? 12 : 0)
        }
    }
}
