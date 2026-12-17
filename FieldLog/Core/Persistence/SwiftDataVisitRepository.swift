import Foundation
import SwiftData

final class SwiftDataVisitRepository: VisitRepository {
    private enum RepositoryError: Error { case visitMissing }
    private let context: ModelContext

    init(container: ModelContainer) {
        context = ModelContext(container)
        context.autosaveEnabled = false
    }

    func save(_ visit: Visit) throws {
        context.insert(VisitEntity(visit))
        try commit()
    }

    func fetchVisits(in interval: DateInterval) throws -> [Visit] {
        let start = interval.start
        let end = interval.end
        let query = FetchDescriptor<VisitEntity>(
            predicate: #Predicate { $0.createdAt >= start && $0.createdAt < end },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try context.fetch(query).map { try $0.visit() }
    }

    func fetchUnsyncedVisits() throws -> [Visit] {
        let synced = SyncStatus.synced.rawValue
        let query = FetchDescriptor<VisitEntity>(
            predicate: #Predicate { $0.syncStatus != synced },
            sortBy: [SortDescriptor(\.createdAt)]
        )
        return try context.fetch(query).map { try $0.visit() }
    }

    func updateSyncStatus(for id: UUID, status: SyncStatus) throws {
        let query = FetchDescriptor<VisitEntity>(predicate: #Predicate { $0.id == id })
        guard let entity = try context.fetch(query).first else {
            throw RepositoryError.visitMissing
        }
        entity.syncStatus = status.rawValue
        try commit()
    }

    private func commit() throws {
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
}
