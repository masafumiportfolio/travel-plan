import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = TravelPlanViewModel()

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.screen {
                case .home:
                    HomeContent(viewModel: viewModel)
                case .destinationSearch:
                    DestinationSearchView(viewModel: viewModel)
                case .tripSetup(let destination):
                    TripSetupView(viewModel: viewModel, destination: destination)
                case .generating:
                    GeneratingView()
                case .itinerary(let plan):
                    ItineraryView(viewModel: viewModel, plan: plan)
                case .error(let message):
                    ErrorView(message: message, viewModel: viewModel)
                }
            }
        }
    }
}

struct HomeContent: View {
    @ObservedObject var viewModel: TravelPlanViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                // Hero header
                VStack(alignment: .leading, spacing: 6) {
                    Text("旅程プランナー")
                        .font(.largeTitle.bold())
                    Text("行き先と日数を選んで\n最適な旅程を自動生成します")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal)

                // New plan button
                Button(action: { viewModel.screen = .destinationSearch }) {
                    HStack(spacing: 14) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("新しい旅程を作成")
                                .font(.headline)
                            Text("行き先・日程・スタイルを選ぶだけ")
                                .font(.caption)
                                .opacity(0.85)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.callout)
                    }
                    .padding(18)
                    .background(
                        LinearGradient(
                            colors: [.blue, Color(red: 0.2, green: 0.5, blue: 1.0)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(.horizontal)

                // Saved plans
                if !viewModel.savedPlans.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("最近の旅程")
                            .font(.title3.bold())
                            .padding(.horizontal)

                        ForEach(viewModel.savedPlans) { plan in
                            SavedPlanCard(plan: plan)
                                .padding(.horizontal)
                                .onTapGesture { viewModel.screen = .itinerary(plan) }
                        }
                    }
                }

                // Popular destinations
                VStack(alignment: .leading, spacing: 12) {
                    Text("人気の旅行先")
                        .font(.title3.bold())
                        .padding(.horizontal)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(Destination.popular.prefix(8)) { destination in
                                DestinationChip(destination: destination)
                                    .onTapGesture { viewModel.selectDestination(destination) }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
            }
            .padding(.vertical)
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarHidden(true)
    }
}

struct SavedPlanCard: View {
    let plan: TravelPlan

    private var dateString: String {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.locale = Locale(identifier: "ja_JP")
        return f.string(from: plan.startDate)
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(flagEmoji(for: plan.destination.country))
                .font(.title)
                .frame(width: 48, height: 48)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 4) {
                Text(plan.destination.name)
                    .font(.headline)
                HStack(spacing: 8) {
                    Text(dateString)
                    Text("·")
                    Text("\(plan.numberOfDays)日間")
                    Text("·")
                    Text(plan.travelStyle.rawValue)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
    }
}

struct DestinationChip: View {
    let destination: Destination

    var body: some View {
        VStack(spacing: 6) {
            Text(flagEmoji(for: destination.country))
                .font(.title)
            Text(destination.name)
                .font(.caption.bold())
            Text(destination.country)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(width: 80)
        .padding(.vertical, 12)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.07), radius: 6, y: 2)
    }
}

struct GeneratingView: View {
    @State private var isAnimating = false

    var body: some View {
        VStack(spacing: 28) {
            ZStack {
                Circle()
                    .stroke(.blue.opacity(0.15), lineWidth: 5)
                    .frame(width: 90, height: 90)
                Circle()
                    .trim(from: 0, to: 0.7)
                    .stroke(
                        LinearGradient(colors: [.blue, .cyan], startPoint: .leading, endPoint: .trailing),
                        style: StrokeStyle(lineWidth: 5, lineCap: .round)
                    )
                    .frame(width: 90, height: 90)
                    .rotationEffect(.degrees(isAnimating ? 360 : 0))
                    .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: isAnimating)
                Image(systemName: "map.fill")
                    .font(.title2)
                    .foregroundStyle(.blue)
            }

            VStack(spacing: 8) {
                Text("旅程を作成中...")
                    .font(.title3.bold())
                Text("観光スポットを検索して\n最適なルートを計算しています")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .onAppear { isAnimating = true }
    }
}

struct ErrorView: View {
    let message: String
    @ObservedObject var viewModel: TravelPlanViewModel

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 56))
                .foregroundStyle(.orange)
            Text("エラーが発生しました")
                .font(.title3.bold())
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Button("ホームに戻る") {
                viewModel.goHome()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
    }
}
