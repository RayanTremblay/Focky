import UIKit
import ManagedSettingsUI
import FamilyControls
import ManagedSettings

/// Custom shield shown when the user opens a blocked app (e.g. TikTok, Instagram).
/// Shows "Focky has blocked this app", a focus/deep work quote, and a message about the commitment.
final class FockyShieldConfigurationDataSource: ShieldConfigurationDataSource {

    private static let quotes = [
        "Focus is saying no to everything except the one thing that matters.",
        "Deep work is the superpower of the 21st century.",
        "The more you concentrate, the more you accomplish.",
        "Monotasking is the new multitasking.",
        "Where attention goes, energy flows.",
        "One hour of focused work beats four hours of distraction.",
        "Calm focus beats frantic busy.",
        "Do one thing at a time. Do it well.",
    ]

    private static let commitmentMessage = "To respect your focus session, you can't use this app right now."

    /// Transparent 1x1 image so the system does not show the default blue hourglass.
    private static var noIcon: UIImage {
        let size = CGSize(width: 1, height: 1)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { _ in }
    }

    private static var randomQuote: String {
        quotes.randomElement() ?? quotes[0]
    }

    private static func appShieldConfiguration(title: String) -> ShieldConfiguration {
        let quote = randomQuote
        let subtitleText = "\(quote)\n\n\(commitmentMessage)"
        return ShieldConfiguration(
            icon: noIcon,
            title: ShieldConfiguration.Label(
                text: title,
                color: .label
            ),
            subtitle: ShieldConfiguration.Label(
                text: subtitleText,
                color: .secondaryLabel
            ),
            primaryButtonLabel: ShieldConfiguration.Label(
                text: "OK",
                color: .white
            ),
            primaryButtonBackgroundColor: UIColor(red: 0.659, green: 0.765, blue: 0.627, alpha: 1.0) // Soft Sage Green
        )
    }

    override func configuration(shielding application: Application) -> ShieldConfiguration {
        Self.appShieldConfiguration(title: "Focky has blocked this app")
    }

    /// Apps blocked by category (e.g. Social Networking) use this; without it the system shows the default shield.
    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        Self.appShieldConfiguration(title: "Focky has blocked this app")
    }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        ShieldConfiguration(
            icon: Self.noIcon,
            title: ShieldConfiguration.Label(text: "Focky has blocked this website", color: .label),
            subtitle: ShieldConfiguration.Label(text: Self.commitmentMessage, color: .secondaryLabel),
            primaryButtonLabel: ShieldConfiguration.Label(text: "OK", color: .white),
            primaryButtonBackgroundColor: UIColor(red: 0.659, green: 0.765, blue: 0.627, alpha: 1.0)
        )
    }

    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        ShieldConfiguration(
            icon: Self.noIcon,
            title: ShieldConfiguration.Label(text: "Focky has blocked this website", color: .label),
            subtitle: ShieldConfiguration.Label(text: Self.commitmentMessage, color: .secondaryLabel),
            primaryButtonLabel: ShieldConfiguration.Label(text: "OK", color: .white),
            primaryButtonBackgroundColor: UIColor(red: 0.659, green: 0.765, blue: 0.627, alpha: 1.0)
        )
    }
}
