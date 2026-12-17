import SwiftUI

struct VisitRowView: View {
    let visit: Visit
    let uploading: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 10))

        VStack(alignment: .leading, spacing: 5) {
            layout {
                VStack(alignment: .leading, spacing: 4) {
                    Text(visit.shopName).font(.subheadline.weight(.semibold))
                    Text(visit.outcome.rawValue).font(.footnote).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: typeSize.isAccessibilitySize ? .leading : .trailing, spacing: 3) {
                    Text(visit.createdAt, style: .time)
                        .font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                    status
                        .font(.caption2.weight(.semibold))
                        .fixedSize(horizontal: !typeSize.isAccessibilitySize, vertical: true)
                }
            }
            if !visit.note.isEmpty {
                Text(visit.note).font(.footnote).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 3)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var status: some View {
        if uploading {
            HStack(spacing: 4) {
                ProgressView().controlSize(.mini)
                Text("Syncing")
            }
        } else {
            switch visit.syncStatus {
            case .synced:
                badge("Synced", "checkmark.circle.fill", .teal)
            case .pending:
                badge("Pending", "clock", .orange)
            case .failed:
                badge("Retry pending", "arrow.clockwise", .orange)
            }
        }
    }

    private func badge(_ title: String, _ icon: String, _ color: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
            Text(title)
        }
        .foregroundStyle(color)
    }
}
