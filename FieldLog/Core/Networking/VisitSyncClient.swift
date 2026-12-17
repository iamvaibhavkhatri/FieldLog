@MainActor
protocol VisitSyncClient {
    /// A real endpoint should use visit.id as its idempotency key.
    func sync(_ visit: Visit) async throws
}
