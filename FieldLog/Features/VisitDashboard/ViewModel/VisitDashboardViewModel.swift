import Foundation
import Observation

@MainActor @Observable
final class VisitDashboardViewModel {
    private let repository: any VisitRepository
    private(set) var visits: [Visit] = []
    private(set) var date = Date.now
    private(set) var loadFailed = false

    init(repository: any VisitRepository) {
        self.repository = repository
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
