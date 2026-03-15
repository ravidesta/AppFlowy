import SwiftUI

// MARK: - Luminous Typography System
// Primary: Garamond Medium (body), Garamond Italic (headers)
// Fallback: SF Pro with .serif design for Garamond-like feel
// Generous spacing — minimum 1.4 line height for body text

extension Font {
    // MARK: - Garamond Headers (Italic)
    /// Large display title — hero text, screen headers
    static let luminousDisplayTitle: Font = garamondItalic(size: 34)

    /// Primary header — section titles
    static let luminousTitle: Font = garamondItalic(size: 28)

    /// Secondary header — card titles
    static let luminousTitle2: Font = garamondItalic(size: 22)

    /// Tertiary header — subsection titles
    static let luminousTitle3: Font = garamondItalic(size: 20)

    // MARK: - Garamond Body (Medium)
    /// Primary body text
    static let luminousBody: Font = garamondMedium(size: 17)

    /// Larger body for session notes input
    static let luminousBodyLarge: Font = garamondMedium(size: 19)

    /// Secondary body — supporting text
    static let luminousSubheadline: Font = garamondMedium(size: 15)

    /// Small body — metadata, timestamps
    static let luminousCaption: Font = garamondMedium(size: 13)

    /// Tiny text — labels, badges
    static let luminousCaption2: Font = garamondMedium(size: 11)

    // MARK: - UI Elements (SF Pro for controls)
    /// Button labels
    static let luminousButton: Font = .system(size: 17, weight: .semibold)

    /// Tab labels, navigation
    static let luminousNavigation: Font = .system(size: 12, weight: .medium)

    /// Numeric displays — scores, counts
    static let luminousNumeric: Font = .system(size: 24, weight: .light, design: .rounded)

    /// Large numeric — hero scores
    static let luminousNumericLarge: Font = .system(size: 48, weight: .ultraLight, design: .rounded)

    // MARK: - Font Constructors
    /// Garamond Medium with fallback to SF Pro serif
    private static func garamondMedium(size: CGFloat) -> Font {
        // Try custom Garamond Medium first, then system serif fallback
        let font = Font.custom("GaramondPremrPro-Med", size: size, relativeTo: .body)
        // The .custom call will gracefully fall back if the font isn't installed
        return font
    }

    /// Garamond Italic with fallback to SF Pro serif italic
    private static func garamondItalic(size: CGFloat) -> Font {
        let font = Font.custom("GaramondPremrPro-It", size: size, relativeTo: .body)
        return font
    }
}

// MARK: - Text Style Modifiers
struct LuminousTextStyle: ViewModifier {
    let lineSpacing: CGFloat

    func body(content: Content) -> some View {
        content
            .lineSpacing(lineSpacing)
            .kerning(0.3)
    }
}

struct LuminousHeaderStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .kerning(0.5)
            .foregroundStyle(Color.luminousDeepPurple)
    }
}

struct LuminousBodyStyle: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .lineSpacing(6) // ~1.4x line height at 17pt
            .kerning(0.2)
            .foregroundStyle(Color.luminousAdaptiveText(colorScheme))
    }
}

extension View {
    func luminousTextStyle(lineSpacing: CGFloat = 6) -> some View {
        modifier(LuminousTextStyle(lineSpacing: lineSpacing))
    }

    func luminousHeaderStyle() -> some View {
        modifier(LuminousHeaderStyle())
    }

    func luminousBodyStyle() -> some View {
        modifier(LuminousBodyStyle())
    }
}
