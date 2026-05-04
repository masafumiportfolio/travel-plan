import SwiftUI

struct ItineraryView: View {
    @ObservedObject var viewModel: TravelPlanViewModel
    let plan: TravelPlan
    @State private var selectedDay: DayPlan?

    private var dateRange: String {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.locale = Locale(identifier: "ja_JP")
        return "\(f.string(from: plan.startDate)) 〜 \(f.string(from: plan.endDate))"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Header card
                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(plan.destination.name)
                                .font(.largeTitle.bold())
                            Text(plan.destination.country)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(flagEmoji(for: plan.destination.country))
                            .font(.system(size: 48))
                    }

                    Divider()

                    HStack(spacing: 20) {
                        Label(dateRange, systemImage: "calendar")
                        Spacer()
                        Label("\(plan.numberOfDays)日間", systemImage: "moon.fill")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                    HStack(spacing: 8) {
                        Text(plan.travelStyle.emoji)
                        Text(plan.travelStyle.rawValue)
                            .font(.subheadline.bold())
                        Text(plan.travelStyle.description)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(10)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .padding()
                .background(.background)

                VStack(spacing: 14) {
                    ForEach(plan.dayPlans) { day in
                        DayCard(day: day)
                            .onTapGesture { selectedDay = day }
                    }
                }
                .padding()
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("旅程")
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(action: { viewModel.goHome() }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("ホーム")
                    }
                }
            }
        }
        .sheet(item: $selectedDay) { day in
            DayDetailView(day: day)
        }
    }
}

struct DayCard: View {
    let day: DayPlan

    private var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "M月d日(EEE)"
        f.locale = Locale(identifier: "ja_JP")
        return f.string(from: day.date)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Day \(day.dayNumber)")
                        .font(.caption.bold())
                        .foregroundStyle(.blue)
                    Text(dateString)
                        .font(.headline)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    if day.totalDistance > 0 {
                        Label(day.formattedTotalDistance, systemImage: "map")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Label("\(day.placeVisits.count)ヶ所", systemImage: "mappin")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Divider()

            VStack(spacing: 0) {
                ForEach(day.placeVisits) { visit in
                    PlaceRow(visit: visit)
                }
            }

            HStack {
                Spacer()
                Text("詳細・地図を見る")
                    .font(.caption.bold())
                    .foregroundStyle(.blue)
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.blue)
            }
        }
        .padding()
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.07), radius: 10, y: 2)
    }
}

struct PlaceRow: View {
    let visit: PlaceVisit

    var body: some View {
        VStack(spacing: 0) {
            if let time = visit.formattedTravelTime, let dist = visit.formattedDistance {
                HStack(spacing: 8) {
                    Spacer().frame(width: 38)
                    RoundedRectangle(cornerRadius: 1)
                        .fill(Color.secondary.opacity(0.3))
                        .frame(width: 2, height: 18)
                    Text("徒歩 \(time)  \(dist)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
            }

            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(visit.place.category.color.opacity(0.12))
                        .frame(width: 32, height: 32)
                    Image(systemName: visit.place.category.icon)
                        .font(.caption)
                        .foregroundStyle(visit.place.category.color)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(visit.place.name)
                        .font(.subheadline.bold())
                        .lineLimit(1)
                    HStack(spacing: 6) {
                        Text(visit.place.category.rawValue)
                            .font(.caption2)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(visit.place.category.color.opacity(0.1))
                            .foregroundStyle(visit.place.category.color)
                            .clipShape(Capsule())
                        Text(visit.place.formattedDuration)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
            }
            .padding(.vertical, 4)
        }
    }
}
