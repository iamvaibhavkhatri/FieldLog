import Foundation

struct MockVisitSyncClient: VisitSyncClient {
    func sync(_ visit: Visit) async throws {
        try await Task.sleep(for: .seconds(1))
    }
}
