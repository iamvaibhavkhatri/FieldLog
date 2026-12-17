import Foundation

struct VisitDraft {
    var shopName = ""
    var outcome: VisitOutcome?
    var note = ""

    var trimmedName: String { shopName.trimmingCharacters(in: .whitespacesAndNewlines) }
    var isValid: Bool { !trimmedName.isEmpty && outcome != nil }

    func visit() -> Visit? {
        guard let outcome, isValid else { return nil }
        return Visit(id: UUID(), shopName: trimmedName, outcome: outcome,
                     note: note.trimmingCharacters(in: .whitespacesAndNewlines),
                     createdAt: .now, syncStatus: .pending)
    }
}
