import SwiftUI
import Inject

/// Second onboarding screen: explains how Focky focus works.
struct OnboardingExplainView: View {
    @ObserveInjection var inject
    @Binding var onboardingStep: Int

    var body: some View {
        ZStack {
            FockyTheme.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 28) {
                    VStack(spacing: 10) {
                        Text("How Focky works")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(FockyTheme.textPrimary)
                        Text("Commit to a focus session and block distractions")
                            .font(.subheadline)
                            .foregroundColor(FockyTheme.textSecondary)
                    }
                    .padding(.top, 16)
                    .multilineTextAlignment(.center)

                    VStack(alignment: .leading, spacing: 16) {
                        ExplainRow(
                            number: 1,
                            title: "Pick your duration",
                            detail: "Choose 25, 50, or 90 minutes for your focus block."
                        )
                        ExplainRow(
                            number: 2,
                            title: "Block distracting apps",
                            detail: "Select apps to block during the session (e.g. social media, games). You can skip this step."
                        )
                        ExplainRow(
                            number: 3,
                            title: "Commit & focus",
                            detail: "Sign the commitment, put your phone aside, and get into the zone. Tap to end when you're done."
                        )
                    }
                    .padding(FockyTheme.cardPadding)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(FockyTheme.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: FockyTheme.cornerRadius)
                            .stroke(FockyTheme.textSecondary.opacity(0.2), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: FockyTheme.cornerRadius))
                    .padding(.horizontal, 20)

                    Button(action: { onboardingStep = 2 }) {
                        Text("Get started")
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
}

// MARK: - Numbered row
private struct ExplainRow: View {
    let number: Int
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Text("\(number)")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(width: 24, height: 24)
                .background(FockyTheme.accent)
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(FockyTheme.textPrimary)
                Text(detail)
                    .font(.footnote)
                    .foregroundColor(FockyTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

#Preview {
    OnboardingExplainView(onboardingStep: .constant(1))
}
