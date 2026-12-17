import Foundation

@MainActor
protocol VisitRepository {
    func save(_ visit: Visit) throws
    func fetchVisits() throws -> [Visit]
    func fetchUnsyncedVisits() throws -> [Visit]
    func updateSyncStatus(for id: UUID, status: SyncStatus) throws
}
