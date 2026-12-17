import Foundation
import Testing
@testable import FieldLog

@MainActor
@Test func addingTodayKeepsEarlierDaysGroupedAndOrdered() throws {
    let repository = SwiftDataVisitRepository(container: try PersistenceContainer.make(inMemory: true))
    let calendar = Calendar.current
    let midnight = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 18)))
    func save(_ name: String, seconds: TimeInterval) throws {
        try repository.save(Visit(id: UUID(), shopName: name, outcome: .closed, note: "",
                                  createdAt: midnight.addingTimeInterval(seconds),
                                  syncStatus: .pending))
    }
    try save("Morning", seconds: -36000)
    try save("Older", seconds: -120000)
    try save("Late", seconds: -1)
    let before = VisitLog(visits: try repository.fetchVisits(), now: midnight)
    #expect(before.today.visits.isEmpty)
    #expect(before.history.map(\.title) == ["December 17th, 2026", "December 16th, 2026"])
    #expect(before.history.first?.visits.map(\.shopName) == ["Late", "Morning"])

    try save("First", seconds: 0)
    try save("Second", seconds: 60)
    let after = VisitLog(visits: try repository.fetchVisits(), now: midnight.addingTimeInterval(60))
    #expect(after.today.visits.map(\.shopName) == ["Second", "First"])
    #expect(after.history.map(\.visits) == before.history.map(\.visits))
    #expect(VisitSummary(visits: after.today.visits).pending == 2)
}
