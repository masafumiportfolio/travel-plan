import Foundation
import Combine

enum AppScreen {
    case home
    case destinationSearch
    case tripSetup(Destination)
    case generating
    case itinerary(TravelPlan)
    case error(String)
}

@MainActor
class TravelPlanViewModel: ObservableObject {
    @Published var screen: AppScreen = .home
    @Published var savedPlans: [TravelPlan] = []
    @Published var searchText = ""
    @Published var filteredDestinations: [Destination] = Destination.popular

    private var searchTask: Task<Void, Never>?

    func selectDestination(_ destination: Destination) {
        screen = .tripSetup(destination)
    }

    func generateItinerary(
        destination: Destination,
        startDate: Date,
        numberOfDays: Int,
        travelStyle: TravelStyle
    ) {
        screen = .generating
        Task {
            do {
                let plan = try await ItineraryService.shared.generateItinerary(
                    destination: destination,
                    startDate: startDate,
                    numberOfDays: numberOfDays,
                    travelStyle: travelStyle
                )
                screen = .itinerary(plan)
                savedPlans.insert(plan, at: 0)
            } catch {
                screen = .error(error.localizedDescription)
            }
        }
    }

    func updateSearch(_ text: String) {
        searchTask?.cancel()
        if text.isEmpty {
            filteredDestinations = Destination.popular
            return
        }
        searchTask = Task {
            try? await Task.sleep(nanoseconds: 300_000_000)
            guard !Task.isCancelled else { return }
            filteredDestinations = Destination.popular.filter {
                $0.name.localizedCaseInsensitiveContains(text) ||
                $0.country.localizedCaseInsensitiveContains(text)
            }
        }
    }

    func goHome() {
        screen = .home
    }

    func deletePlan(at offsets: IndexSet) {
        savedPlans.remove(atOffsets: offsets)
    }
}
