import SwiftUI

struct DestinationSearchView: View {
    @ObservedObject var viewModel: TravelPlanViewModel
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("目的地を検索...", text: $viewModel.searchText)
                    .focused($isFocused)
                    .onChange(of: viewModel.searchText) { _, text in
                        viewModel.updateSearch(text)
                    }
                if !viewModel.searchText.isEmpty {
                    Button {
                        viewModel.searchText = ""
                        viewModel.updateSearch("")
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(12)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding()

            List(viewModel.filteredDestinations) { destination in
                Button(action: { viewModel.selectDestination(destination) }) {
                    DestinationRow(destination: destination)
                }
                .buttonStyle(.plain)
            }
            .listStyle(.plain)
        }
        .navigationTitle("目的地を選択")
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
        .onAppear { isFocused = true }
    }
}

struct DestinationRow: View {
    let destination: Destination

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color(.tertiarySystemBackground))
                    .frame(width: 44, height: 44)
                Text(flagEmoji(for: destination.country))
                    .font(.title3)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(destination.name)
                    .font(.headline)
                Text(destination.country)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}
