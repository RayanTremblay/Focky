import SwiftUI
import Inject

/// Final onboarding step: preview focus flow — duration, I commit → commit flow → paywall → done.
struct OnboardingFocusPreviewView: View {
    @ObserveInjection var inject
    @Binding var onboardingStep: Int
    @AppStorage("focky_username") private var username: String = "Me"
    @State private var durationMinutes: Int = 25
    @State private var showCommitContract: Bool = false
    @State private var showPaywall: Bool = false

    private static let durationOptions = [25, 50, 90]

    var body: some View {
        VStack(spacing: 0) {
            Text("Try it now")
                .font(.headline)
                .foregroundColor(FockyTheme.textSecondary)
                .padding(.top, 32)

            Text("\(durationMinutes) min")
                .font(.system(size: 56, weight: .light))
                .foregroundColor(FockyTheme.textPrimary)
                .padding(.top, 24)
                .frame(maxWidth: .infinity)

            Picker("Duration", selection: $durationMinutes) {
                ForEach(Self.durationOptions, id: \.self) { minutes in
                    Text("\(minutes) min").tag(minutes)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 24)
            .padding(.top, 16)

            Spacer()

            Button(action: { showCommitContract = true }) {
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
        .background(FockyTheme.background)
        .sheet(isPresented: $showCommitContract) {
            let endTime = Calendar.current.date(byAdding: .minute, value: durationMinutes, to: Date()) ?? Date()
            CommitFlowView(
                isPresented: $showCommitContract,
                username: $username,
                durationMinutes: durationMinutes,
                endTime: endTime,
                onCommitted: {
                    showCommitContract = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                        showPaywall = true
                    }
                }
            )
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView(
                onSubscribe: {
                    showPaywall = false
                    onboardingStep = 3
                },
                subscribeOnly: true
            )
        }
        .enableInjection()
    }
}

#Preview {
    OnboardingFocusPreviewView(onboardingStep: .constant(2))
}
