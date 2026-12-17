struct VisitSummary {
    let total: Int
    let synced: Int
    var pending: Int { total - synced }

    init(visits: [Visit]) {
        total = visits.count
        synced = visits.count { $0.syncStatus == .synced }
    }
}
