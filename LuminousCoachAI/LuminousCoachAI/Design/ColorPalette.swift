import SwiftUI

// MARK: - Luminous Color Palette
// A warm, organic, regal palette — cream rather than white,
// gold rather than yellow, deep rather than dark.

extension Color {
    // Primary Brand Colors
    static let luminousGold = Color(hex: "C9A84C")        // Warmth, wisdom, brand identity
    static let luminousDeepPurple = Color(hex: "4A2D6B")   // Depth, consciousness, inner work
    static let luminousWarmWhite = Color(hex: "FAF7F2")    // Space, breath, light mode bg
    static let luminousSoftCharcoal = Color(hex: "1E1E24")  // Grounding, dark mode bg
    static let luminousAccentRose = Color(hex: "D4727A")    // Highlights, gentle attention
    static let luminousSuccessGreen = Color(hex: "6BAF7A")  // Progress, growth, completion

    // Extended Palette — Tactile & Luminous
    static let luminousCream = Color(hex: "F5F0E8")         // Card backgrounds, warm depth
    static let luminousParchment = Color(hex: "EDE7DB")     // Subtle contrast, input fields
    static let luminousGoldLight = Color(hex: "E8D9A0")     // Gold wash, gradient endpoints
    static let luminousGoldDeep = Color(hex: "A88B3D")      // Pressed states, depth
    static let luminousPurpleLight = Color(hex: "7B5EA7")   // Hover/focus states
    static let luminousPurpleMist = Color(hex: "E8E0F0")    // Subtle purple tint
    static let luminousCharcoalLight = Color(hex: "2A2A32")  // Dark mode cards
    static let luminousShadow = Color(hex: "1A1A20")        // Dark mode deepest

    // Semantic Colors
    static let luminousBackground = Color("LuminousBackground")
    static let luminousCardBackground = Color("LuminousCardBackground")
    static let luminousTextPrimary = Color("LuminousTextPrimary")
    static let luminousTextSecondary = Color("LuminousTextSecondary")

    // Gradients
    static let luminousGoldGradient = LinearGradient(
        colors: [luminousGold, luminousGoldLight],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let luminousHeaderGradient = LinearGradient(
        colors: [luminousGold.opacity(0.3), Color.clear],
        startPoint: .top,
        endPoint: .bottom
    )

    static let luminousRadialGradient = RadialGradient(
        colors: [luminousGold, luminousDeepPurple],
        center: .center,
        startRadius: 20,
        endRadius: 150
    )

    static let luminousPurpleGradient = LinearGradient(
        colors: [luminousDeepPurple, luminousPurpleLight],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Hex Color Initializer
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Adaptive Color Helpers
extension Color {
    /// Returns the appropriate background color for the current color scheme
    static func luminousAdaptiveBackground(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? luminousSoftCharcoal : luminousWarmWhite
    }

    static func luminousAdaptiveCard(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? luminousCharcoalLight : luminousCream
    }

    static func luminousAdaptiveText(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? luminousWarmWhite : luminousSoftCharcoal
    }

    static func luminousAdaptiveSecondaryText(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: "A0A0A8") : Color(hex: "6B6B73")
    }
}
