import Foundation

struct VisitLog {
    struct Day: Identifiable {
        let id: Date
        let visits: [Visit]

        var title: String {
            let locale = Locale(identifier: "en_US")
            let month = id.formatted(.dateTime.month(.wide).locale(locale))
            let year = id.formatted(.dateTime.year().locale(locale))
            let formatter = NumberFormatter()
            formatter.locale = locale
            formatter.numberStyle = .ordinal
            let day = Calendar.current.component(.day, from: id)
            let ordinal = formatter.string(from: NSNumber(value: day)) ?? String(day)
            return "\(month) \(ordinal), \(year)"
        }
    }

    let today: Day
    let history: [Day]

    // Grouping preserves the repository's newest-first order within each day.
    init(visits: [Visit], now: Date, calendar: Calendar = .current) {
        let start = calendar.startOfDay(for: now)
        var groups = Dictionary(grouping: visits) { calendar.startOfDay(for: $0.createdAt) }
        today = Day(id: start, visits: groups.removeValue(forKey: start) ?? [])
        history = groups.map { Day(id: $0.key, visits: $0.value) }.sorted { $0.id > $1.id }
    }
}
