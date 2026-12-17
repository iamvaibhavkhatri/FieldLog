import Foundation

struct Visit: Identifiable, Sendable, Equatable {
    let id: UUID
    let shopName: String
    let outcome: VisitOutcome
    let note: String
    let createdAt: Date
    let syncStatus: SyncStatus
}
