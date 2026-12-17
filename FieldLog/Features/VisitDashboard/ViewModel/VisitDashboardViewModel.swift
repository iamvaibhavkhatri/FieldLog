import Foundation
import Observation

@MainActor @Observable
final class VisitDashboardViewModel {
    private let repository: any VisitRepository
    private(set) var visits: [Visit] = []
    private(set) var date = Date.now
    private(set) var loadFailed = false

    let sync: VisitSyncService
    private let client: MockVisitSyncClient

    init(dependencies: AppDependencies) {
        repository = dependencies.repository
        sync = dependencies.sync
        client = dependencies.client
    }

    var isOffline: Bool {
        get { client.isOffline }
        set {
            client.isOffline = newValue
            if newValue { sync.pause() } else { refresh() }
        }
    }

    func refresh() {
        reload()
        if !isOffline { sync.requestSync() }
    }

    func reload() {
        date = .now
        guard let day = Calendar.current.dateInterval(of: .day, for: date) else { return }
        do {
            visits = try repository.fetchVisits(in: day)
            loadFailed = false
        } catch {
            loadFailed = true
        }
    }
}
