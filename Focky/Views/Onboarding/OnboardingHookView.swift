import SwiftUI
import Inject

// MARK: - Why focus? (what brings you here)
enum OnboardingHookReason: String, CaseIterable, Identifiable {
    case getDistracted = "I get distracted easily"
    case focusBetter = "I want to focus better"
    case wasteTime = "I waste time on my phone"
    case deepWork = "I need to finish deep work"
    case justExploring = "Just exploring"

    var id: String { rawValue }
}

struct OnboardingHookView: View {
    @ObserveInjection var inject
    @Binding var onboardingStep: Int
    @State private var selectedReasons: Set<OnboardingHookReason> = []

    var body: some View {
        ZStack {
            FockyTheme.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 28) {
                    VStack(spacing: 16) {
                        Image(systemName: "target")
                            .font(.system(size: 56))
                            .foregroundStyle(FockyTheme.accent)
                        Text("Welcome to Focky")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(FockyTheme.textPrimary)
                        Text("Why do you want to focus?")
                            .font(.title3)
                            .foregroundColor(FockyTheme.textSecondary)
                    }
                    .padding(.top, 16)
                    .multilineTextAlignment(.center)

                    VStack(spacing: 12) {
                        ForEach(OnboardingHookReason.allCases) { reason in
                            HookOptionRow(
                                title: reason.rawValue,
                                isSelected: selectedReasons.contains(reason)
                            ) {
                                if selectedReasons.contains(reason) {
                                    selectedReasons.remove(reason)
                                } else {
                                    selectedReasons.insert(reason)
                                }
                            }
                        }
                    }
                    .padding(.horizontal)

                    Button(action: continueTapped) {
                        Text("Continue")
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(FockyTheme.accent)
                            .clipShape(RoundedRectangle(cornerRadius: FockyTheme.cornerRadius))
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 40)
                }
            }
        }
        .enableInjection()
    }

    private func continueTapped() {
        let reasonsArray = selectedReasons.map(\.rawValue)
        UserDefaults.standard.set(reasonsArray, forKey: "focky_onboarding_reasons")
        onboardingStep = 1
    }
}

// MARK: - Option row (card style, tappable)
private struct HookOptionRow: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(FockyTheme.textPrimary)
                    .multilineTextAlignment(.leading)
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundColor(isSelected ? FockyTheme.accent : FockyTheme.textSecondary.opacity(0.6))
            }
            .padding(FockyTheme.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(isSelected ? FockyTheme.cardBackgroundSelected : FockyTheme.cardBackground)
            .overlay(
                RoundedRectangle(cornerRadius: FockyTheme.cornerRadius)
                    .stroke(isSelected ? FockyTheme.accent.opacity(0.6) : FockyTheme.textSecondary.opacity(0.2), lineWidth: isSelected ? 2 : 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: FockyTheme.cornerRadius))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    OnboardingHookView(onboardingStep: .constant(0))
}
