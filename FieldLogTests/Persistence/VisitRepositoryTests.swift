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
    #expect(try reader.fetchVisits() == [visit])
    #expect(try reader.fetchUnsyncedVisits() == [visit])
}
