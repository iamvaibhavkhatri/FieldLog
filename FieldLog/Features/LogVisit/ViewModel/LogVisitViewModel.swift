import Observation

@MainActor @Observable
final class LogVisitViewModel {
    private let repository: any VisitRepository
    var draft = VisitDraft()
    var saveFailed = false
    private(set) var saved = false

    init(repository: any VisitRepository) {
        self.repository = repository
    }

    func save() {
        guard !saved, let visit = draft.visit() else { return }
        do {
            try repository.save(visit)
            saved = true
        } catch {
            saveFailed = true
        }
    }
}
