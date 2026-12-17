import SwiftUI

struct VisitRowView: View {
    let visit: Visit
    let uploading: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(visit.shopName).font(.headline)
                Spacer()
                Text(visit.createdAt, style: .time)
                    .font(.caption).foregroundStyle(.secondary)
            }
            Text(visit.outcome.rawValue).font(.subheadline.weight(.medium))
            if !visit.note.isEmpty {
                Text(visit.note).font(.subheadline).foregroundStyle(.secondary)
            }
            Group {
                if uploading {
                    HStack {
                        ProgressView().controlSize(.mini)
                        Text("Syncing")
                    }
                } else {
                    switch visit.syncStatus {
                    case .synced:
                        Label("Synced", systemImage: "checkmark.circle.fill").foregroundStyle(.teal)
                    case .pending:
                        Label("Pending sync", systemImage: "clock").foregroundStyle(.orange)
                    case .failed:
                        Label("Retry pending", systemImage: "arrow.clockwise").foregroundStyle(.orange)
                    }
                }
            }
            .font(.caption.weight(.semibold))
            .padding(.top, 4)
        }
        .padding(.vertical, 8)
        .accessibilityElement(children: .combine)
    }
}
