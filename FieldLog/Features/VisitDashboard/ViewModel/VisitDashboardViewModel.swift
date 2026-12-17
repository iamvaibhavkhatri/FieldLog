import Foundation
import Observation

@MainActor @Observable
final class VisitDashboardViewModel {
    private let repository: any VisitRepository
    private(set) var log = VisitLog(visits: [], now: .now)
    private(set) var loadFailed = false

    let sync: VisitSyncService
    private let network: NetworkMonitor
    private static let offlineKey = "simulateOffline"
    var simulateOffline = UserDefaults.standard.bool(forKey: offlineKey) {
        didSet {
            UserDefaults.standard.set(simulateOffline, forKey: Self.offlineKey)
            updateSync()
        }
    }

    init(dependencies: AppDependencies) {
        repository = dependencies.repository
        sync = dependencies.sync
        network = dependencies.network
    }

    var offlineTitle: String? {
        if simulateOffline { return "Simulated offline" }
        return network.isConnected == false ? "No network connection" : nil
    }

    func activate() {
        network.start { [weak self] in self?.updateSync() }
        refresh()
    }

    func deactivate() {
        network.stop()
        sync.pause()
    }

    private func updateSync() {
        if network.isConnected == true && !simulateOffline {
            sync.requestSync()
        } else {
            sync.pause()
        }
    }

    func refresh() {
        reload()
        updateSync()
    }

    func reload() {
        do {
            log = VisitLog(visits: try repository.fetchVisits(), now: .now)
            loadFailed = false
        } catch {
            loadFailed = true
        }
    }
}
