import WidgetKit
import SwiftUI

struct SubTrackrEntry: TimelineEntry {
    let date: Date
    let monthlyTotal: String
    let subCount: String
    let nextName: String
    let nextCost: String
    let nextDays: String
}

struct SubTrackrProvider: TimelineProvider {
    func placeholder(in context: Context) -> SubTrackrEntry {
        SubTrackrEntry(
            date: Date(),
            monthlyTotal: "$24.99",
            subCount: "3",
            nextName: "Netflix",
            nextCost: "$15.99",
            nextDays: "In 5 days"
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (SubTrackrEntry) -> Void) {
        let entry = getEntryFromUserDefaults()
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SubTrackrEntry>) -> Void) {
        let entry = getEntryFromUserDefaults()
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }

    private func getEntryFromUserDefaults() -> SubTrackrEntry {
        let defaults = UserDefaults(suiteName: "group.com.subtrackr.subtrackr")

        let monthlyTotal = defaults?.string(forKey: "monthly_total") ?? "$0.00"
        let subCount = defaults?.string(forKey: "sub_count") ?? "0"
        let nextName = defaults?.string(forKey: "next_name") ?? ""
        let nextCost = defaults?.string(forKey: "next_cost") ?? ""
        let nextDaysRaw = defaults?.string(forKey: "next_days") ?? ""

        var nextDaysText = ""
        if let days = Int(nextDaysRaw) {
            switch days {
            case 0: nextDaysText = "Today"
            case 1: nextDaysText = "Tomorrow"
            case let d where d > 0: nextDaysText = "In \(d) days"
            default: nextDaysText = "\(-days)d ago"
            }
        }

        return SubTrackrEntry(
            date: Date(),
            monthlyTotal: monthlyTotal,
            subCount: subCount,
            nextName: nextName,
            nextCost: nextCost,
            nextDays: nextDaysText
        )
    }
}

struct SubTrackrWidgetEntryView: View {
    var entry: SubTrackrEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("SubTrackr")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.secondary)

            Text(entry.monthlyTotal)
                .font(.system(size: 28, weight: .black))
                .foregroundColor(.white)

            Text("/month")
                .font(.system(size: 11))
                .foregroundColor(.secondary)

            Divider()
                .background(Color.gray.opacity(0.3))

            if !entry.nextName.isEmpty {
                HStack {
                    Text("Next up")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(entry.nextDays)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Color(red: 0.306, green: 0.271, blue: 0.894))
                }

                HStack {
                    Text(entry.nextName)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Spacer()
                    Text(entry.nextCost)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                }
            }
        }
        .padding(16)
        .containerBackground(for: .widget) {
            Color(red: 0.11, green: 0.11, blue: 0.118)
        }
    }
}

@main
struct SubTrackrWidget: Widget {
    let kind: String = "SubTrackrWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SubTrackrProvider()) { entry in
            SubTrackrWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("SubTrackr")
        .description("Track your subscription spending at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
