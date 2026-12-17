import Foundation
import Observation

@Observable
final class MockVisitSyncClient: VisitSyncClient {
    private static let key = "simulateOffline"
    var isOffline = UserDefaults.standard.bool(forKey: key) {
        didSet { UserDefaults.standard.set(isOffline, forKey: Self.key) }
    }

    func sync(_ visit: Visit) async throws {
        try await Task.sleep(for: .seconds(1))
        if isOffline { throw URLError(.notConnectedToInternet) }
    }
}
