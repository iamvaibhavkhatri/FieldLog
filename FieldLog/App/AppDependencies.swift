struct AppDependencies {
    let repository: any VisitRepository

    init() throws {
        repository = SwiftDataVisitRepository(container: try PersistenceContainer.make())
    }
}
