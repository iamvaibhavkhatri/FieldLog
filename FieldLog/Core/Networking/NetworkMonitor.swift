import Network
import Observation

@MainActor @Observable
final class NetworkMonitor {
    private var monitor: NWPathMonitor?
    private(set) var isConnected: Bool?

    func start(onChange: @escaping @MainActor () -> Void) {
        guard monitor == nil else { return }
        let watcher = NWPathMonitor()
        monitor = watcher
        watcher.pathUpdateHandler = { @Sendable [weak self, weak watcher] path in
            let connected = path.status == .satisfied
            Task { @MainActor in
                guard let self, let watcher, self.monitor === watcher else { return }
                guard self.isConnected != connected else { return }
                self.isConnected = connected
                onChange()
            }
        }
        watcher.start(queue: .main)
    }

    func stop() {
        monitor?.cancel()
        monitor = nil
        isConnected = nil
    }
}
