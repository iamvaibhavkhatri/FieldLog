import Foundation
import Testing
@testable import FieldLog

@MainActor
private final class ScriptedClient: VisitSyncClient {
    var calls: [UUID] = []

    func sync(_ visit: Visit) async throws {
        calls.append(visit.id)
        if calls.count == 1 { throw URLError(.timedOut) }
    }
}

@MainActor
@Test func retryRecoversAnOlderVisitWithoutUploadingItTwiceAfterSuccess() async throws {
    let repository = SwiftDataVisitRepository(container: try PersistenceContainer.make(inMemory: true))
    let id = UUID()
    try repository.save(Visit(id: id, shopName: "City Mart", outcome: .closed, note: "",
                              createdAt: .distantPast, syncStatus: .pending))
    let client = ScriptedClient()
    let service = VisitSyncService(repository: repository, client: client, delays: [])

    await service.requestSync().value
    let failed = try #require(repository.fetchUnsyncedVisits().first)
    #expect(failed.id == id)
    #expect(failed.syncStatus == .failed)

    await service.requestSync().value
    #expect(try repository.fetchUnsyncedVisits().isEmpty)
    await service.requestSync().value
    #expect(client.calls == [id, id])
}
