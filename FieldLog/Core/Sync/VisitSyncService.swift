import Foundation
import Observation

@MainActor @Observable
final class VisitSyncService {
    private let repository: any VisitRepository
    private let client: any VisitSyncClient
    private let delays: [Duration]
    private(set) var uploadingID: UUID?
    private(set) var revision = 0
    private(set) var storageError = false

    private var worker: Task<Void, Never>?
    private var retry: Task<Void, Never>?
    private var needsPass = false
    private var attempt = 0

    init(repository: any VisitRepository, client: any VisitSyncClient,
         delays: [Duration] = [.seconds(2), .seconds(4), .seconds(8)]) {
        self.repository = repository
        self.client = client
        self.delays = delays
    }

    func pause() {
        retry?.cancel()
        worker?.cancel()
        needsPass = false
    }

    @discardableResult
    func requestSync(isConnected: Bool?, simulateOffline: Bool) -> Task<Void, Never>? {
        // Until iOS delivers the first path, keep visits safely queued.
        guard isConnected == true, !simulateOffline else {
            pause()
            return nil
        }
        retry?.cancel()
        attempt = 0
        return enqueue()
    }

    // A save during an upload requires another fetch after the current snapshot.
    private func enqueue() -> Task<Void, Never> {
        needsPass = true
        if let worker { return worker }
        let task = Task {
            while needsPass && !Task.isCancelled {
                needsPass = false
                await runPass()
            }
            worker = nil
            // A resume can arrive before cancellation finishes.
            if needsPass { _ = enqueue() }
        }
        worker = task
        return task
    }

    private func runPass() async {
        storageError = false
        var failed = false
        defer { uploadingID = nil }
        do {
            for visit in try repository.fetchUnsyncedVisits() {
                try Task.checkCancellation()
                uploadingID = visit.id
                let status: SyncStatus
                do {
                    try await client.sync(visit)
                    try Task.checkCancellation()
                    status = .synced
                } catch {
                    try Task.checkCancellation()
                    status = .failed
                    failed = true
                }
                try repository.updateSyncStatus(for: visit.id, status: status)
                revision += 1
            }
        } catch is CancellationError {
            return
        } catch {
            storageError = true
            failed = true
        }
        if failed && !needsPass && !Task.isCancelled { scheduleRetry() }
    }

    private func scheduleRetry() {
        guard attempt < delays.count else { return }
        let delay = delays[attempt]
        attempt += 1
        retry = Task {
            do {
                try await Task.sleep(for: delay)
                try Task.checkCancellation()
                _ = enqueue()
            } catch {
                // A manual refresh, backgrounding or offline mode cancels this timer.
            }
        }
    }
}
