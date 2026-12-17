import Foundation
import Testing
@testable import FieldLog

@MainActor
@Test func savedVisitSurvivesANewContext() throws {
    let container = try PersistenceContainer.make(inMemory: true)
    let date = Date(timeIntervalSince1970: 1_700_000_000)
    let visit = Visit(id: UUID(), shopName: "River Market", outcome: .followUp,
                      note: "Call Tuesday", createdAt: date, syncStatus: .pending)
    try SwiftDataVisitRepository(container: container).save(visit)

    let reader = SwiftDataVisitRepository(container: container)
    let day = try #require(Calendar.current.dateInterval(of: .day, for: date))
    #expect(try reader.fetchVisits(in: day) == [visit])
    #expect(try reader.fetchUnsyncedVisits() == [visit])
}
