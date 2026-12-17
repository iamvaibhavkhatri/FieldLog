struct AppDependencies {
    let repository: any VisitRepository

    let network = NetworkMonitor()
    let sync: VisitSyncService

    init() throws {
        repository = SwiftDataVisitRepository(container: try PersistenceContainer.make())
        sync = VisitSyncService(repository: repository, client: MockVisitSyncClient())
    }
}
