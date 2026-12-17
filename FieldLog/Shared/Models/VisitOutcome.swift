enum VisitOutcome: String, CaseIterable, Sendable {
    case orderPlaced = "Order placed"
    case followUp = "Follow-up needed"
    case notInterested = "Not interested"
    case closed = "Shop closed"
}
