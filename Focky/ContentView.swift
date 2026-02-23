import SwiftUI
import Inject

struct ContentView: View {
    @ObserveInjection var inject
    @StateObject private var focusSessionStore = FocusSessionStore()
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("focky_onboarding_step") private var onboardingStep = 0
    @AppStorage("focky_dark_mode") private var darkModeEnabled = false

    private let onboardingTotalSteps = 3

    private var showOnboarding: Bool {
        onboardingStep < onboardingTotalSteps
    }

    var body: some View {
        Group {
            if !showOnboarding {
                MainTabView(focusSessionStore: focusSessionStore)
            } else {
                VStack(spacing: 0) {
                    OnboardingProgressBar(currentStep: onboardingStep, totalSteps: onboardingTotalSteps)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                        .padding(.bottom, 8)
                    if onboardingStep == 0 {
                        OnboardingHookView(onboardingStep: $onboardingStep)
                    } else if onboardingStep == 1 {
                        OnboardingExplainView(onboardingStep: $onboardingStep)
                    } else {
                        OnboardingFocusPreviewView(onboardingStep: $onboardingStep)
                    }
                }
                .background(FockyTheme.background)
            }
        }
        .preferredColorScheme(darkModeEnabled ? .dark : .light)
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .background {
                focusSessionStore.saveActiveSession()
            }
        }
        .enableInjection()
    }
}

#Preview {
    ContentView()
}
