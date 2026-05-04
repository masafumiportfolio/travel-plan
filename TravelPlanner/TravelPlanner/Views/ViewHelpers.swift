import SwiftUI

extension PlaceCategory {
    var color: Color {
        switch self {
        case .sightseeing: return .blue
        case .nature: return .green
        case .food: return .orange
        case .shopping: return .pink
        case .culture: return .purple
        case .entertainment: return .yellow
        case .museum: return .brown
        }
    }
}

func flagEmoji(for country: String) -> String {
    switch country {
    case "日本": return "🇯🇵"
    case "フランス": return "🇫🇷"
    case "アメリカ": return "🇺🇸"
    case "イギリス": return "🇬🇧"
    case "タイ": return "🇹🇭"
    case "シンガポール": return "🇸🇬"
    case "イタリア": return "🇮🇹"
    default: return "🌍"
    }
}

struct StatView: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .font(.callout)
            Text(value)
                .font(.headline)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
