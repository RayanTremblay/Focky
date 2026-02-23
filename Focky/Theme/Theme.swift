import SwiftUI

// MARK: - Focky design system
// Light: warm off-white background (#F6F7F3), soft sage accent (#A8C3A0), charcoal text (#2E2E2E).
// Dark: adaptive colors from Assets. All colors use asset catalog for preferredColorScheme.

enum FockyTheme {
    // Backgrounds (adaptive: light = warm off-white, dark = dark gray)
    static let background = Color("FockyBackground")
    static let cardBackground = Color("FockyCardBackground")
    static let cardBackgroundSelected = Color("FockyCardBackgroundSelected")

    // Accent (adaptive: soft sage green)
    static let accent = Color("FockyAccent")
    static let accentLight = Color("FockyAccentLight")

    // Text (adaptive: charcoal primary, gray secondary)
    static let textPrimary = Color("FockyTextPrimary")
    static let textSecondary = Color("FockyTextSecondary")

    // Layout
    static let cornerRadius: CGFloat = 16
    static let cornerRadiusLarge: CGFloat = 24
    static let cardPadding: CGFloat = 20
}
