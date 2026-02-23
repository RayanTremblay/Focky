import SwiftUI
import Inject

// MARK: - Home tab: Focus only — duration + I commit → commit flow → focus session
struct HomeContainerView: View {
    @ObserveInjection var inject
    @ObservedObject var focusSessionStore: FocusSessionStore
    @AppStorage("focky_username") private var username: String = "Me"
    @State private var showFocusCommitContract: Bool = false
    @State private var showFocusSession: Bool = false
    @State private var focusSessionEnd: Date?
    @State private var focusDurationMinutes: Int = 25

    var body: some View {
        FocusHomeView(
            durationMinutes: $focusDurationMinutes,
            onCommit: {
                focusSessionEnd = Calendar.current.date(byAdding: .minute, value: focusDurationMinutes, to: Date())
                showFocusCommitContract = true
            }
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FockyTheme.background)
        .sheet(isPresented: $showFocusCommitContract) {
            let endTime = focusSessionEnd ?? Calendar.current.date(byAdding: .minute, value: focusDurationMinutes, to: Date())!
            CommitFlowView(
                isPresented: $showFocusCommitContract,
                username: $username,
                durationMinutes: focusDurationMinutes,
                endTime: endTime,
                onCommitted: {
                    focusSessionStore.startSession(durationMinutes: focusDurationMinutes)
                    showFocusSession = true
                }
            )
        }
        .fullScreenCover(isPresented: $showFocusSession) {
            if let end = focusSessionEnd {
                FocusSessionView(
                    sessionEnd: end,
                    durationMinutes: focusDurationMinutes,
                    focusSessionStore: focusSessionStore,
                    onDismiss: {
                        focusSessionEnd = nil
                        showFocusSession = false
                    }
                )
            }
        }
        .enableInjection()
    }
}

// MARK: - Focus home: scrollable circle duration + 25/50/90 quick select + I commit
struct FocusHomeView: View {
    @ObserveInjection var inject
    @Binding var durationMinutes: Int
    var onCommit: () -> Void

    private static let durationOptions = [25, 50, 90]

    var body: some View {
        VStack(spacing: 0) {
            Text("My focus")
                .font(.headline)
                .foregroundColor(FockyTheme.textSecondary)
                .padding(.top, 32)

            // Quick select 25 / 50 / 90 above the circle
            Picker("Duration", selection: $durationMinutes) {
                ForEach(FocusHomeView.durationOptions, id: \.self) { minutes in
                    Text("\(minutes) min").tag(minutes)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 8)

            // Circle: swipe to set duration in minutes
            DurationWheelView(selection: $durationMinutes)
                .frame(width: 260, height: 260)
                .padding(.vertical, 20)

            Spacer()

            Button(action: onCommit) {
                HStack(spacing: 8) {
                    Image(systemName: "hand.raised.fill")
                    Text("I commit")
                        .fontWeight(.semibold)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(FockyTheme.accent)
                .clipShape(RoundedRectangle(cornerRadius: FockyTheme.cornerRadiusLarge))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .enableInjection()
    }
}

// MARK: - Circle that fills as you swipe; fill = duration in minutes (e.g. 5–90)
private struct DurationWheelView: View {
    @Binding var selection: Int

    @State private var progress: CGFloat = 0
    @State private var isDragging = false

    private let trackLineWidth: CGFloat = 14
    private let minDuration: Int = 5
    private let maxDuration: Int = 90

    private var range: Int { maxDuration - minDuration }

    /// Map progress [0,1] to duration in minutes (5...90)
    private func duration(from p: CGFloat) -> Int {
        let value = minDuration + Int(round(p * CGFloat(range)))
        return min(maxDuration, max(minDuration, value))
    }

    /// Progress for a given duration
    private func progress(for minutes: Int) -> CGFloat {
        let clamped = min(maxDuration, max(minDuration, minutes))
        return CGFloat(clamped - minDuration) / CGFloat(range)
    }

    /// Angle (0...1) from touch in circle; 0 = top, clockwise.
    private func progressFrom(location: CGPoint, in size: CGSize) -> CGFloat {
        let cx = size.width / 2
        let cy = size.height / 2
        let dx = location.x - cx
        let dy = location.y - cy
        // Top = 0, clockwise = positive. atan2(dx, -dy) gives that.
        var angle = atan2(dx, -dy)
        if angle < 0 { angle += 2 * .pi }
        return angle / (2 * .pi)
    }

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                // Track: empty circle
                Circle()
                    .stroke(FockyTheme.textSecondary.opacity(0.25), lineWidth: trackLineWidth)

                // Fill: arc that grows as progress increases (start at top, clockwise)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        FockyTheme.accent,
                        style: StrokeStyle(lineWidth: trackLineWidth, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(isDragging ? nil : .easeOut(duration: 0.25), value: progress)

                // Center: duration label
                Text("\(selection) min")
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundColor(FockyTheme.textPrimary)

                // Invisible hit area for drag
                Circle()
                    .fill(Color.clear)
                    .contentShape(Circle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                isDragging = true
                                let p = progressFrom(location: value.location, in: size)
                                progress = min(1, max(0, p))
                                selection = duration(from: progress)
                            }
                            .onEnded { _ in
                                isDragging = false
                                let targetProgress = progress(for: selection)
                                withAnimation(.easeOut(duration: 0.2)) {
                                    progress = targetProgress
                                }
                            }
                    )
            }
            .frame(width: size.width, height: size.height)
        }
        .aspectRatio(1, contentMode: .fit)
        .onAppear {
            progress = progress(for: selection)
        }
        .onChange(of: selection) { newValue in
            guard !isDragging else { return }
            let targetProgress = progress(for: newValue)
            if abs(progress - targetProgress) > 0.01 {
                withAnimation(.easeOut(duration: 0.2)) {
                    progress = targetProgress
                }
            }
        }
    }
}

#Preview("Home container") {
    HomeContainerView(focusSessionStore: FocusSessionStore())
}
