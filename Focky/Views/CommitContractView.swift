import SwiftUI
import Inject

/// Focus commitment contract: sign to start a focus session.
struct CommitContractView: View {
    @ObserveInjection var inject
    @Binding var isPresented: Bool
    @Binding var username: String
    var durationMinutes: Int
    var endTime: Date
    var onCommitted: (() -> Void)? = nil
    @State private var fingerprintFilled: Bool = false
    @State private var isPressingFingerprint: Bool = false
    @State private var committed: Bool = false

    private var contractDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        return formatter.string(from: Date())
    }

    private var signerName: String {
        username.isEmpty ? "the undersigned" : username
    }

    private var endTimeText: String {
        let f = DateFormatter()
        f.timeStyle = .short
        return f.string(from: endTime)
    }

    private var durationText: String { "\(durationMinutes) minutes" }

    var body: some View {
        VStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 2.5)
                .fill(FockyTheme.textSecondary.opacity(0.4))
                .frame(width: 36, height: 5)
                .padding(.top, 12)

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .center, spacing: 8) {
                        Text("FOCUS COMMITMENT")
                            .font(.system(size: 13, weight: .bold))
                            .tracking(1.2)
                            .foregroundColor(FockyTheme.textSecondary)

                        Text("Dated: \(contractDate)")
                            .font(.caption)
                            .foregroundColor(FockyTheme.textSecondary.opacity(0.9))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 20)

                    VStack(alignment: .leading, spacing: 14) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("I, \(signerName), hereby commit to a focus session of \(durationText), ending at \(endTimeText). I will avoid distractions and use this time to focus on what matters.")
                                .font(.subheadline)
                                .foregroundColor(FockyTheme.textPrimary)
                                .lineSpacing(5)
                                .fixedSize(horizontal: false, vertical: true)
                            Text("I understand that Focky has blocked distracting apps and that I cannot use these apps for the duration of this focus session.")
                                .font(.subheadline)
                                .foregroundColor(FockyTheme.textPrimary)
                                .lineSpacing(5)
                                .fixedSize(horizontal: false, vertical: true)
                            Text("I understand that after signing this contract my focus session starts and I put my phone aside until the session ends or I choose to end it.")
                                .font(.subheadline)
                                .foregroundColor(FockyTheme.textPrimary)
                                .lineSpacing(5)
                                .fixedSize(horizontal: false, vertical: true)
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
                    .padding(.bottom, 24)

                    VStack(spacing: 20) {
                        Rectangle()
                            .fill(FockyTheme.textSecondary.opacity(0.2))
                            .frame(height: 1)
                            .padding(.horizontal, 8)

                        Text("SIGNATURE")
                            .font(.system(size: 11, weight: .semibold))
                            .tracking(1)
                            .foregroundColor(FockyTheme.textSecondary)

                        ContractFingerprintView(
                            isFilled: $fingerprintFilled,
                            isPressing: $isPressingFingerprint
                        )

                        Text("Press and hold to sign")
                            .font(.caption2)
                            .foregroundColor(FockyTheme.textSecondary.opacity(0.8))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 32)
                    .padding(.horizontal, FockyTheme.cardPadding)
                    .background(FockyTheme.cardBackground.opacity(0.8))
                    .overlay(
                        RoundedRectangle(cornerRadius: FockyTheme.cornerRadius)
                            .stroke(FockyTheme.textSecondary.opacity(0.25), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: FockyTheme.cornerRadius))

                    if committed {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(FockyTheme.accent)
                            Text("Signed")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(FockyTheme.accent)
                        }
                        .padding(.top, 16)
                    }
                }
                .padding(24)
            }

            Button(action: {
                if fingerprintFilled {
                    committed = true
                    onCommitted?()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        isPresented = false
                    }
                } else {
                    isPresented = false
                }
            }) {
                Text(fingerprintFilled ? "Done" : "Cancel")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(fingerprintFilled ? FockyTheme.accent : FockyTheme.textSecondary)
                    .clipShape(RoundedRectangle(cornerRadius: FockyTheme.cornerRadiusLarge))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FockyTheme.background)
        .enableInjection()
    }
}

// MARK: - Fingerprint that fills when user holds thumb on it
struct ContractFingerprintView: View {
    @Binding var isFilled: Bool
    @Binding var isPressing: Bool

    var body: some View {
        ZStack {
            Image(systemName: "touchid")
                .font(.system(size: 56))
                .foregroundStyle(
                    isFilled ? FockyTheme.accent : FockyTheme.textSecondary.opacity(0.4)
                )

            Image(systemName: "touchid")
                .font(.system(size: 56))
                .foregroundStyle(FockyTheme.accent)
                .scaleEffect(isFilled ? 1.0 : 0.3)
                .opacity(isFilled ? 1 : 0)
                .animation(.easeInOut(duration: 0.25), value: isFilled)
        }
        .frame(width: 80, height: 80)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isFilled {
                        isPressing = true
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isFilled = true
                        }
                    }
                }
                .onEnded { _ in
                    isPressing = false
                }
        )
    }
}

#Preview {
    let end = Calendar.current.date(byAdding: .minute, value: 25, to: Date()) ?? Date()
    return CommitContractView(isPresented: .constant(true), username: .constant("Alex"), durationMinutes: 25, endTime: end, onCommitted: nil)
}
