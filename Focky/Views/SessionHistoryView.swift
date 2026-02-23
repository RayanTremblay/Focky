import SwiftUI
import Inject

/// Focus session history and average focus time.
struct SessionHistoryView: View {
    @ObserveInjection var inject
    @ObservedObject var focusSessionStore: FocusSessionStore

    private var focusSessionsWithDuration: [FocusSession] {
        focusSessionStore.completedSessions.filter { $0.sessionDuration() != nil }
    }

    private var averageFocusSeconds: TimeInterval? {
        let durations = focusSessionsWithDuration.compactMap { $0.sessionDuration() }
        guard !durations.isEmpty else { return nil }
        return durations.reduce(0, +) / Double(durations.count)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("Focus history")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(FockyTheme.textPrimary)
                    .padding(.top, 8)

                if let avg = averageFocusSeconds {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "chart.bar.fill")
                                .font(.title3)
                                .foregroundColor(FockyTheme.accent)
                            Text("Average focus time")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(FockyTheme.textSecondary)
                        }
                        Text(FocusSession.formatDuration(avg))
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(FockyTheme.textPrimary)
                        Text("Across \(focusSessionsWithDuration.count) session\(focusSessionsWithDuration.count == 1 ? "" : "s")")
                            .font(.caption)
                            .foregroundColor(FockyTheme.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(FockyTheme.cardPadding)
                    .background(FockyTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: FockyTheme.cornerRadius))
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Focus sessions")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(FockyTheme.textSecondary)

                    if focusSessionStore.completedSessions.isEmpty {
                        Text("Complete a focus session to see your history here.")
                            .font(.subheadline)
                            .foregroundColor(FockyTheme.textSecondary.opacity(0.9))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(FockyTheme.cardPadding)
                    } else {
                        ForEach(focusSessionStore.completedSessions) { session in
                            FocusSessionHistoryRow(session: session)
                        }
                    }
                }
                .padding(.bottom, 40)
            }
            .padding(.horizontal, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FockyTheme.background)
        .enableInjection()
    }
}

// MARK: - Focus session row
private struct FocusSessionHistoryRow: View {
    let session: FocusSession

    private var dateText: String {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f.string(from: session.actualStart ?? session.intendedEnd)
    }

    private var intendedText: String {
        "\(session.intendedDurationMinutes) min planned"
    }

    private var durationText: String? {
        session.sessionDuration().map { FocusSession.formatDuration($0) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(dateText)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(FockyTheme.textPrimary)
            Text(intendedText)
                .font(.caption)
                .foregroundColor(FockyTheme.textSecondary)
            if let dur = durationText {
                HStack(spacing: 4) {
                    Image(systemName: "target")
                        .font(.caption2)
                    Text(dur)
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .foregroundColor(FockyTheme.accent)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(FockyTheme.cardPadding)
        .background(FockyTheme.cardBackground)
        .overlay(
            RoundedRectangle(cornerRadius: FockyTheme.cornerRadius)
                .stroke(FockyTheme.textSecondary.opacity(0.2), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: FockyTheme.cornerRadius))
    }
}

#Preview {
    SessionHistoryView(focusSessionStore: FocusSessionStore())
}
