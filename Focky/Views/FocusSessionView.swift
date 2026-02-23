import SwiftUI
import Inject

struct FocusSessionView: View {
    @ObserveInjection var inject
    let sessionEnd: Date
    let durationMinutes: Int
    @ObservedObject var focusSessionStore: FocusSessionStore
    var onDismiss: () -> Void

    @StateObject private var appBlockManager = AppBlockManager.shared
    @State private var quoteIndex: Int = 0
    @State private var showEndSessionPopup: Bool = false
    @State private var showUnblockPrompt: Bool = false
    @State private var showWelcomeMessage: Bool = false
    /// Seconds left until sessionEnd; updates every second. When ≤ 0, session auto-ends.
    @State private var secondsRemaining: TimeInterval = 0
    @State private var hasAutoEnded: Bool = false

    private var sessionTimeText: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return "Until \(formatter.string(from: sessionEnd))"
    }

    /// Countdown string "MM:SS" or "H:MM:SS"
    private static func countdownText(from seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds))
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%d:%02d", m, s)
    }

    private let focusQuotes: [String] = [
        "Concentrate all your thoughts upon the work at hand. The sun's rays do not burn until brought to a focus.",
        "Focus is the art of knowing what to ignore.",
        "The successful warrior is the average man, with laser-like focus.",
        "Where focus goes, energy flows.",
        "One reason so few of us achieve what we truly want is that we never direct our focus.",
    ]

    var body: some View {
        ZStack {
            FockyTheme.background
                .ignoresSafeArea()

            VStack(spacing: 48) {
                Spacer()

                // Countdown: MM:SS or H:MM:SS
                VStack(spacing: 4) {
                    Text(Self.countdownText(from: secondsRemaining))
                        .font(.system(size: 44, weight: .light, design: .monospaced))
                        .foregroundColor(FockyTheme.textPrimary)
                    Text(sessionTimeText)
                        .font(.caption)
                        .foregroundColor(FockyTheme.textSecondary.opacity(0.8))
                }
                .padding(.bottom, 8)

                // Focus icon with subtle pulse
                TimelineView(.animation(minimumInterval: 1/20)) { context in
                    let t = context.date.timeIntervalSinceReferenceDate
                    Image(systemName: "target")
                        .font(.system(size: 56, weight: .light))
                        .foregroundStyle(FockyTheme.accent)
                        .opacity(0.75 + 0.25 * sin(t * 1.5))
                        .scaleEffect(1.0 + 0.04 * sin(t * 1.5))
                }
                .padding(.bottom, 8)

                Text(focusQuotes[quoteIndex])
                    .font(.subheadline)
                    .italic()
                    .foregroundColor(FockyTheme.textSecondary.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .frame(minHeight: 60)

                Spacer()

                Text("Tap to end session")
                    .font(.caption)
                    .foregroundColor(FockyTheme.textSecondary.opacity(0.5))
                    .padding(.bottom, 48)
            }
        }
        .overlay {
            if showWelcomeMessage {
                welcomeOverlay
            }
        }
        .overlay {
            if showUnblockPrompt {
                UnblockAppsPromptView(
                    sessionLabel: "Focus",
                    onUnblock: {
                        appBlockManager.isBlockingEnabled = false
                        showUnblockPrompt = false
                        onDismiss()
                    },
                    onNotNow: {
                        showUnblockPrompt = false
                        onDismiss()
                    }
                )
                .transition(.opacity.combined(with: .scale(scale: 0.92)))
                .zIndex(101)
            }
        }
        .overlay {
            if showEndSessionPopup {
                EndSessionPopupView(
                    sessionStart: focusSessionStore.currentSession?.actualStart,
                    intendedWindow: focusSessionStore.currentSession.map { s in
                        let start = s.actualStart ?? sessionEnd
                        return (start: start, end: sessionEnd)
                    },
                    isFocusSession: true,
                    onStay: { showEndSessionPopup = false },
                    onEndSession: {
                        showEndSessionPopup = false
                        focusSessionStore.recordActualEndAndComplete()
                        if appBlockManager.hasSelectedApps && appBlockManager.isBlockingEnabled {
                            showUnblockPrompt = true
                        } else {
                            onDismiss()
                        }
                    }
                )
                .transition(.opacity.combined(with: .scale(scale: 0.92)))
                .zIndex(100)
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: showEndSessionPopup)
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: showUnblockPrompt)
        .onAppear {
            focusSessionStore.recordActualStart()
            startQuoteRotation()
            secondsRemaining = sessionEnd.timeIntervalSince(Date())
            withAnimation(.easeOut(duration: 0.7)) {
                showWelcomeMessage = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                withAnimation(.easeOut(duration: 0.8)) {
                    showWelcomeMessage = false
                }
            }
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
            let remaining = sessionEnd.timeIntervalSince(Date())
            secondsRemaining = remaining
            if remaining <= 0 && !hasAutoEnded {
                hasAutoEnded = true
                focusSessionStore.recordActualEndAndComplete()
                if appBlockManager.hasSelectedApps && appBlockManager.isBlockingEnabled {
                    showUnblockPrompt = true
                } else {
                    onDismiss()
                }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            showEndSessionPopup = true
        }
        .enableInjection()
    }

    private var welcomeOverlay: some View {
        VStack(spacing: 12) {
            Image(systemName: "target")
                .font(.system(size: 32))
                .foregroundStyle(FockyTheme.accent)
            Text("Focus time. Put your phone aside and get into the zone.")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(FockyTheme.textPrimary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 20)
        .background(FockyTheme.background.opacity(0.95))
        .clipShape(RoundedRectangle(cornerRadius: FockyTheme.cornerRadiusLarge))
        .shadow(color: .black.opacity(0.15), radius: 16, x: 0, y: 6)
        .padding(.horizontal, 40)
        .opacity(showWelcomeMessage ? 1 : 0)
        .scaleEffect(showWelcomeMessage ? 1 : 0.92)
        .animation(.easeOut(duration: 0.5), value: showWelcomeMessage)
    }

    private func startQuoteRotation() {
        _ = Timer.scheduledTimer(withTimeInterval: 12, repeats: true) { _ in
            DispatchQueue.main.async {
                withAnimation(.easeInOut(duration: 0.6)) {
                    quoteIndex = (quoteIndex + 1) % focusQuotes.count
                }
            }
        }
    }
}

// MARK: - Unblock apps after focus session
struct UnblockAppsPromptView: View {
    var sessionLabel: String = "Focus"
    var onUnblock: () -> Void
    var onNotNow: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture(perform: onNotNow)

            VStack(spacing: 20) {
                Image(systemName: "app.badge.checkmark")
                    .font(.system(size: 40))
                    .foregroundStyle(FockyTheme.accent)

                Text("\(sessionLabel) session finished")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(FockyTheme.textPrimary)

                Text("Do you want to unblock apps now?")
                    .font(.subheadline)
                    .foregroundColor(FockyTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                HStack(spacing: 12) {
                    Button(action: onNotNow) {
                        Text("Not now")
                            .fontWeight(.semibold)
                            .foregroundColor(FockyTheme.textPrimary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(FockyTheme.cardBackground)
                            .clipShape(RoundedRectangle(cornerRadius: FockyTheme.cornerRadius))
                    }
                    .buttonStyle(.plain)

                    Button(action: onUnblock) {
                        Text("Unblock apps")
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(FockyTheme.accent)
                            .clipShape(RoundedRectangle(cornerRadius: FockyTheme.cornerRadius))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(28)
            .background(FockyTheme.background)
            .clipShape(RoundedRectangle(cornerRadius: FockyTheme.cornerRadiusLarge))
            .shadow(color: .black.opacity(0.15), radius: 24, x: 0, y: 8)
            .padding(.horizontal, 32)
        }
    }
}

// MARK: - End session confirmation popup
struct EndSessionPopupView: View {
    var sessionStart: Date?
    var intendedWindow: (start: Date, end: Date)?
    var isFocusSession: Bool = true
    var onStay: () -> Void
    var onEndSession: () -> Void

    private var sessionDurationText: String? {
        guard let start = sessionStart else { return nil }
        return FocusSession.formatDuration(Date().timeIntervalSince(start))
    }

    private var intendedWindowText: String? {
        guard let window = intendedWindow else { return nil }
        let f = DateFormatter()
        f.timeStyle = .short
        return "\(f.string(from: window.start)) → \(f.string(from: window.end))"
    }

    private var stayMessage: String {
        isFocusSession ? "Your future focused self might thank you for staying… but it's your call." : "Your future well-rested self might miss you… but it's your call."
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture(perform: onStay)

            VStack(spacing: 20) {
                Text(isFocusSession ? "🎯" : "😴")
                    .font(.system(size: 44))

                Text("Leaving already?")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(FockyTheme.textPrimary)

                if let duration = sessionDurationText {
                    VStack(spacing: 6) {
                        Text("This session: \(duration)")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(FockyTheme.accent)
                        if let window = intendedWindowText {
                            Text("Planned: \(window)")
                                .font(.caption)
                                .foregroundColor(FockyTheme.textSecondary)
                        }
                    }
                }

                Text(stayMessage)
                    .font(.subheadline)
                    .foregroundColor(FockyTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal)

                HStack(spacing: 12) {
                    Button(action: onStay) {
                        Text("Stay")
                            .fontWeight(.semibold)
                            .foregroundColor(FockyTheme.textPrimary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(FockyTheme.cardBackground)
                            .clipShape(RoundedRectangle(cornerRadius: FockyTheme.cornerRadius))
                    }
                    .buttonStyle(.plain)

                    Button(action: onEndSession) {
                        Text("End session")
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(FockyTheme.accent)
                            .clipShape(RoundedRectangle(cornerRadius: FockyTheme.cornerRadius))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(28)
            .background(FockyTheme.background)
            .clipShape(RoundedRectangle(cornerRadius: FockyTheme.cornerRadiusLarge))
            .shadow(color: .black.opacity(0.15), radius: 24, x: 0, y: 8)
            .padding(.horizontal, 32)
        }
    }
}

#Preview {
    let end = Calendar.current.date(byAdding: .minute, value: 25, to: Date()) ?? Date()
    return FocusSessionView(
        sessionEnd: end,
        durationMinutes: 25,
        focusSessionStore: FocusSessionStore(),
        onDismiss: {}
    )
}
