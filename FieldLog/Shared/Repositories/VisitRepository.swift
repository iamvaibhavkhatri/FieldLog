import Foundation

@MainActor
protocol VisitRepository {
    func save(_ visit: Visit) throws
    func fetchVisits(in interval: DateInterval) throws -> [Visit]
    func fetchUnsyncedVisits() throws -> [Visit]
    func updateSyncStatus(for id: UUID, status: SyncStatus) throws
}
