struct AppDependencies {
    let repository: any VisitRepository

    let client = MockVisitSyncClient()
    let sync: VisitSyncService

    init() throws {
        repository = SwiftDataVisitRepository(container: try PersistenceContainer.make())
        sync = VisitSyncService(repository: repository, client: client)
    }
}
