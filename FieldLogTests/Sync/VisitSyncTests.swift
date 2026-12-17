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

    await service.requestSync(isConnected: true, simulateOffline: false)?.value
    let failed = try #require(repository.fetchUnsyncedVisits().first)
    #expect(failed.id == id)
    #expect(failed.syncStatus == .failed)

    await service.requestSync(isConnected: true, simulateOffline: false)?.value
    #expect(try repository.fetchUnsyncedVisits().isEmpty)
    await service.requestSync(isConnected: true, simulateOffline: false)?.value
    #expect(client.calls == [id, id])
}

@MainActor
private final class InterruptibleClient: VisitSyncClient {
    var onUpload: (() -> Void)?
    var calls = 0

    func sync(_ visit: Visit) async throws {
        calls += 1
        onUpload?() // Simulate an acknowledgement arriving just as connectivity drops.
    }
}

@MainActor
@Test func offlineVisitsWaitForAnAvailablePathAndSurviveInterruptedUploads() async throws {
    let repository = SwiftDataVisitRepository(container: try PersistenceContainer.make(inMemory: true))
    let visit = Visit(id: UUID(), shopName: "Hilltop", outcome: .closed, note: "",
                      createdAt: .now, syncStatus: .pending)
    try repository.save(visit)
    let client = InterruptibleClient()
    let service = VisitSyncService(repository: repository, client: client)

    await service.requestSync(isConnected: nil, simulateOffline: false)?.value
    await service.requestSync(isConnected: false, simulateOffline: false)?.value
    await service.requestSync(isConnected: true, simulateOffline: true)?.value
    #expect(client.calls == 0)

    client.onUpload = { [weak service] in
        service?.requestSync(isConnected: false, simulateOffline: false)
    }
    await service.requestSync(isConnected: true, simulateOffline: false)?.value
    #expect(client.calls == 1)
    #expect(try repository.fetchUnsyncedVisits() == [visit])

    client.onUpload = nil
    await service.requestSync(isConnected: true, simulateOffline: false)?.value
    #expect(client.calls == 2)
    #expect(try repository.fetchVisits().first?.syncStatus == .synced)
}
