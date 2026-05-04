import SwiftUI

struct TripSetupView: View {
    @ObservedObject var viewModel: TravelPlanViewModel
    let destination: Destination

    @State private var startDate = Date()
    @State private var numberOfDays = 3
    @State private var travelStyle = TravelStyle.moderate

    private var endDate: Date {
        Calendar.current.date(byAdding: .day, value: numberOfDays - 1, to: startDate) ?? startDate
    }

    private var endDateString: String {
        let f = DateFormatter()
        f.dateStyle = .long
        f.locale = Locale(identifier: "ja_JP")
        return f.string(from: endDate)
    }

    var body: some View {
        Form {
            Section {
                HStack {
                    Text(flagEmoji(for: destination.country))
                        .font(.title2)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(destination.name)
                            .font(.headline)
                        Text(destination.country)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
            } header: {
                Text("目的地")
            }

            Section {
                DatePicker(
                    "出発日",
                    selection: $startDate,
                    in: Date()...,
                    displayedComponents: .date
                )
                .environment(\.locale, Locale(identifier: "ja_JP"))

                Stepper(value: $numberOfDays, in: 1...14) {
                    HStack {
                        Text("日数")
                        Spacer()
                        Text("\(numberOfDays)日間")
                            .foregroundStyle(.secondary)
                    }
                }

                HStack {
                    Text("帰着予定日")
                    Spacer()
                    Text(endDateString)
                        .foregroundStyle(.secondary)
                        .font(.subheadline)
                }
            } header: {
                Text("旅行期間")
            }

            Section {
                ForEach(TravelStyle.allCases, id: \.self) { style in
                    HStack(spacing: 12) {
                        Text(style.emoji)
                            .font(.title2)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(style.rawValue)
                                .font(.headline)
                            Text(style.description)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if travelStyle == style {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.blue)
                                .font(.title3)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture { travelStyle = style }
                    .padding(.vertical, 4)
                }
            } header: {
                Text("旅行スタイル")
            } footer: {
                Text("スタイルによって1日の観光地数が変わります")
            }
        }
        .navigationTitle("旅行の設定")
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(action: { viewModel.screen = .destinationSearch }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("戻る")
                    }
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: {
                    viewModel.generateItinerary(
                        destination: destination,
                        startDate: startDate,
                        numberOfDays: numberOfDays,
                        travelStyle: travelStyle
                    )
                }) {
                    Text("旅程を作成")
                        .font(.headline)
                }
            }
        }
    }
}
