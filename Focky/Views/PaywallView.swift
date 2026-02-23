import SwiftUI
import Inject

enum PaywallPlan: String, CaseIterable {
    case yearly
    case monthly
}

/// Paywall: unlock Focky for focus sessions, app blocking, and history.
struct PaywallView: View {
    @ObserveInjection var inject
    var onSubscribe: () -> Void
    var onMaybeLater: (() -> Void)?
    var subscribeOnly: Bool = false

    @State private var selectedPlan: PaywallPlan = .yearly

    private static let yearlyPrice: Double = 19.99
    private static let monthlyPrice: Double = 9.99
    private static let yearlyPricePerMonth: Double = 1.66
    private static var yearlySavingsVsMonthly: Double {
        (monthlyPrice * 12) - yearlyPrice
    }
    private static var yearlySavingsPercent: Int {
        Int(round((yearlySavingsVsMonthly / (monthlyPrice * 12)) * 100))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Image(systemName: "target")
                    .font(.system(size: 48))
                    .foregroundStyle(FockyTheme.accent)

                Text("Unlock Focky")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(FockyTheme.textPrimary)

                Text("Block distracting apps, commit to focus sessions, and track your progress. Get into the zone—every time.")
                    .font(.subheadline)
                    .foregroundColor(FockyTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                PaywallPlanRow(
                    title: "Yearly",
                    subtitle: "3 days free, then \(formatPrice(Self.yearlyPrice))/year (\(formatPrice(Self.yearlyPricePerMonth))/month)",
                    badge: "Best value",
                    savingsText: "Save \(Self.yearlySavingsPercent)% vs monthly",
                    isSelected: selectedPlan == .yearly
                ) {
                    selectedPlan = .yearly
                }

                PaywallPlanRow(
                    title: "Monthly",
                    subtitle: "\(formatPrice(Self.monthlyPrice))/month",
                    badge: nil,
                    savingsText: "Save \(formatPrice(Self.yearlySavingsVsMonthly))/year with yearly",
                    isSelected: selectedPlan == .monthly
                ) {
                    selectedPlan = .monthly
                }

                Button(action: onSubscribe) {
                    Text(selectedPlan == .yearly ? "Start 3-day free trial" : "Subscribe")
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(FockyTheme.accent)
                        .clipShape(RoundedRectangle(cornerRadius: FockyTheme.cornerRadius))
                }
                .padding(.top, 8)

                if !subscribeOnly, let onMaybeLater = onMaybeLater {
                    Button(action: onMaybeLater) {
                        Text("Maybe later")
                            .font(.subheadline)
                            .foregroundColor(FockyTheme.textSecondary)
                    }
                    .padding(.top, 4)
                }
            }
            .padding(28)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FockyTheme.background)
        .enableInjection()
    }

    private func formatPrice(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "en_US")
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 2
        return formatter.string(from: NSNumber(value: value)) ?? "$\(value)"
    }
}

// MARK: - Plan row (tappable card)
private struct PaywallPlanRow: View {
    let title: String
    let subtitle: String
    let badge: String?
    let savingsText: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(FockyTheme.textPrimary)
                    if let badge = badge {
                        Text(badge)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(FockyTheme.accent)
                            .clipShape(Capsule())
                    }
                    Spacer()
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(FockyTheme.accent)
                    }
                }
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(FockyTheme.textSecondary)
                Text(savingsText)
                    .font(.caption)
                    .foregroundColor(FockyTheme.accent)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(FockyTheme.cardPadding)
            .background(isSelected ? FockyTheme.cardBackgroundSelected : FockyTheme.cardBackground)
            .overlay(
                RoundedRectangle(cornerRadius: FockyTheme.cornerRadius)
                    .stroke(isSelected ? FockyTheme.accent : FockyTheme.textSecondary.opacity(0.2), lineWidth: isSelected ? 2 : 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: FockyTheme.cornerRadius))
        }
        .buttonStyle(.plain)
    }
}

#Preview("Subscribe only") {
    PaywallView(onSubscribe: {}, subscribeOnly: true)
}
#Preview("With Maybe later") {
    PaywallView(onSubscribe: {}, onMaybeLater: {})
}
