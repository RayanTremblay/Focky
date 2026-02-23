import Foundation

/// A focus session: intended duration and end time, plus actual start/end when the user opened/closed the focus screen.
struct FocusSession: Identifiable, Codable {
    let id: UUID
    /// Intended duration in minutes (e.g. 25, 50, 90).
    let intendedDurationMinutes: Int
    /// When the focus session is intended to end (start + duration).
    let intendedEnd: Date
    var actualStart: Date?
    var actualEnd: Date?

    init(id: UUID = UUID(), intendedDurationMinutes: Int, intendedEnd: Date, actualStart: Date? = nil, actualEnd: Date? = nil) {
        self.id = id
        self.intendedDurationMinutes = intendedDurationMinutes
        self.intendedEnd = intendedEnd
        self.actualStart = actualStart
        self.actualEnd = actualEnd
    }

    func sessionDuration(from referenceEnd: Date = Date()) -> TimeInterval? {
        guard let start = actualStart else { return nil }
        let end = actualEnd ?? referenceEnd
        return end.timeIntervalSince(start)
    }

    static func formatDuration(_ seconds: TimeInterval) -> String {
        let totalMinutes = Int(seconds / 60)
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }
}

/// Tracks the current focus session and completed focus sessions.
final class FocusSessionStore: ObservableObject {
    @Published private(set) var currentSession: FocusSession?
    @Published private(set) var completedSessions: [FocusSession] = []
    @Published var lastCompletedSessionDuration: TimeInterval?

    private let completedKey = "focky_completed_focus_sessions"
    private let activeSessionKey = "focky_active_focus_session"

    init() {
        loadCompletedSessions()
        endPersistedSessionIfNeeded()
    }

    func startSession(durationMinutes: Int) {
        let start = Date()
        let end = Calendar.current.date(byAdding: .minute, value: durationMinutes, to: start) ?? start
        currentSession = FocusSession(intendedDurationMinutes: durationMinutes, intendedEnd: end)
        saveActiveSession()
    }

    func recordActualStart() {
        guard var session = currentSession else { return }
        session.actualStart = Date()
        currentSession = session
        saveActiveSession()
    }

    func recordActualEndAndComplete() {
        guard var session = currentSession else { return }
        let actualEnd = Date()
        session.actualEnd = actualEnd
        let start = session.actualStart ?? actualEnd
        lastCompletedSessionDuration = actualEnd.timeIntervalSince(start)
        currentSession = nil
        completedSessions.insert(session, at: 0)
        saveCompletedSessions()
        clearActiveSession()
    }

    func clearLastCompletedSessionDuration() {
        lastCompletedSessionDuration = nil
    }

    func saveActiveSession() {
        guard let session = currentSession else { return }
        guard let data = try? JSONEncoder().encode(session) else { return }
        UserDefaults.standard.set(data, forKey: activeSessionKey)
    }

    private func clearActiveSession() {
        UserDefaults.standard.removeObject(forKey: activeSessionKey)
    }

    private func endPersistedSessionIfNeeded() {
        guard let data = UserDefaults.standard.data(forKey: activeSessionKey),
              let session = try? JSONDecoder().decode(FocusSession.self, from: data) else { return }
        clearActiveSession()
        var ended = session
        ended.actualEnd = Date()
        completedSessions.insert(ended, at: 0)
        saveCompletedSessions()
    }

    private func loadCompletedSessions() {
        guard let data = UserDefaults.standard.data(forKey: completedKey),
              let decoded = try? JSONDecoder().decode([FocusSession].self, from: data) else { return }
        completedSessions = decoded
    }

    private func saveCompletedSessions() {
        guard let data = try? JSONEncoder().encode(completedSessions) else { return }
        UserDefaults.standard.set(data, forKey: completedKey)
    }
}
