import SwiftUI
import Inject
import FamilyControls

/// Two-step commit flow for focus: (1) Choose apps to block, (2) Focus contract + sign.
struct CommitFlowView: View {
    @ObserveInjection var inject
    @Binding var isPresented: Bool
    @Binding var username: String
    var durationMinutes: Int
    var endTime: Date
    var onCommitted: () -> Void

    @StateObject private var appBlockManager = AppBlockManager.shared
    @State private var step: Int = 1
    @State private var selection = FamilyActivitySelection()
    @State private var isRequestingAuth = false

    var body: some View {
        Group {
            if step == 1 {
                blockAppsStep
            } else {
                contractStep
                    .overlay(alignment: .topLeading) {
                        Button {
                            step = 1
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.left")
                                Text("Back")
                            }
                            .font(.body.weight(.medium))
                            .foregroundColor(FockyTheme.accent)
                            .padding(.leading, 16)
                            .padding(.top, 56)
                        }
                    }
            }
        }
        .onAppear {
            if let saved = appBlockManager.savedSelection {
                selection = saved
            }
        }
        .enableInjection()
    }

    private var blockAppsStep: some View {
        VStack(spacing: 0) {
            Text("Block apps during focus")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(FockyTheme.textPrimary)
                .padding(.top, 24)
            Text("Choose apps you want to block during this focus session (e.g. TikTok, Instagram). You can skip this step.")
                .font(.subheadline)
                .foregroundColor(FockyTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
                .padding(.top, 8)

            if #available(iOS 16.0, *) {
                switch appBlockManager.authorizationStatus {
                case .notDetermined:
                    VStack(spacing: 20) {
                        Button {
                            requestAuthorization()
                        } label: {
                            HStack {
                                Label("Allow access to choose apps", systemImage: "lock.open.fill")
                                if isRequestingAuth { Spacer(); ProgressView() }
                            }
                        }
                        .disabled(isRequestingAuth)
                        .padding(.top, 24)
                        skipAndContinueButton
                    }
                case .denied:
                    Text("Screen Time access was denied. You can enable it in Settings later.")
                        .font(.caption)
                        .foregroundColor(FockyTheme.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding()
                    skipAndContinueButton
                case .approved:
                    VStack(spacing: 0) {
                        FamilyActivityPicker(selection: $selection)
                            .onChange(of: selection) { newValue in
                                appBlockManager.savedSelection = newValue
                            }
                        skipAndContinueButton
                    }
                @unknown default:
                    skipAndContinueButton
                }
            } else {
                skipAndContinueButton
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FockyTheme.background)
    }

    private var skipAndContinueButton: some View {
        Button(action: goToContract) {
            Text("Continue to contract")
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(FockyTheme.accent)
                .clipShape(RoundedRectangle(cornerRadius: FockyTheme.cornerRadiusLarge))
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .padding(.bottom, 32)
    }

    private func requestAuthorization() {
        guard #available(iOS 16.0, *) else { return }
        isRequestingAuth = true
        Task { @MainActor in
            await appBlockManager.requestAuthorization()
            isRequestingAuth = false
        }
    }

    private func goToContract() {
        let hasSelection = !selection.applicationTokens.isEmpty || !selection.categoryTokens.isEmpty
        if hasSelection {
            appBlockManager.isBlockingEnabled = true
            appBlockManager.savedSelection = selection
            appBlockManager.applyShield(using: selection)
        } else {
            appBlockManager.savedSelection = selection
        }
        step = 2
    }

    private var contractStep: some View {
        CommitContractView(
            isPresented: $isPresented,
            username: $username,
            durationMinutes: durationMinutes,
            endTime: endTime,
            onCommitted: onCommitted
        )
    }
}
