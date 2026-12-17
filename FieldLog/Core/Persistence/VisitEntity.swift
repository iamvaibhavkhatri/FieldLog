import Foundation
import SwiftData

@Model
final class VisitEntity {
    @Attribute(.unique) var id: UUID
    var shopName: String
    var outcome: String
    var note: String
    var createdAt: Date
    var syncStatus: String

    init(_ visit: Visit) {
        id = visit.id
        shopName = visit.shopName
        outcome = visit.outcome.rawValue
        note = visit.note
        createdAt = visit.createdAt
        syncStatus = visit.syncStatus.rawValue
    }

    func visit() throws -> Visit {
        guard let outcome = VisitOutcome(rawValue: outcome),
              let status = SyncStatus(rawValue: syncStatus) else {
            throw CocoaError(.coderInvalidValue)
        }
        return Visit(id: id, shopName: shopName, outcome: outcome, note: note,
                     createdAt: createdAt, syncStatus: status)
    }
}
