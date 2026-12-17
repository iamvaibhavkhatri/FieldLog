import SwiftData

enum PersistenceContainer {
    static func make(inMemory: Bool = false) throws -> ModelContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: inMemory)
        return try ModelContainer(for: VisitEntity.self, configurations: config)
    }
}
