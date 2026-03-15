import SwiftUI

// MARK: - Luminous Card
// Tactile, 3D, warm — soft shadows, rounded corners at 16pt,
// cream backgrounds with subtle depth.

struct LuminousCard<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        content()
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.luminousAdaptiveCard(colorScheme))
                    .shadow(
                        color: colorScheme == .dark
                            ? Color.black.opacity(0.4)
                            : Color.luminousGoldDeep.opacity(0.08),
                        radius: 12,
                        x: 0,
                        y: 6
                    )
                    .shadow(
                        color: colorScheme == .dark
                            ? Color.black.opacity(0.2)
                            : Color.luminousGoldDeep.opacity(0.04),
                        radius: 2,
                        x: 0,
                        y: 1
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        colorScheme == .dark
                            ? Color.white.opacity(0.06)
                            : Color.luminousGold.opacity(0.12),
                        lineWidth: 0.5
                    )
            )
    }
}

// MARK: - Gold Accent Card
struct LuminousAccentCard<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        content()
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        colorScheme == .dark
                            ? Color.luminousCharcoalLight
                            : Color.luminousCream
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color.luminousGold.opacity(0.06))
                    )
                    .shadow(
                        color: Color.luminousGold.opacity(0.15),
                        radius: 16,
                        x: 0,
                        y: 8
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.luminousGold.opacity(0.2), lineWidth: 1)
            )
    }
}

// MARK: - Glass Card (Material)
struct LuminousGlassCard<Content: View>: View {
    let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        content()
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.ultraThinMaterial)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
            )
    }
}

// MARK: - Card Previews
#Preview("Cards") {
    VStack(spacing: 20) {
        LuminousCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Standard Card")
                    .font(.luminousTitle2)
                    .luminousHeaderStyle()
                Text("Warm, tactile, with gentle depth.")
                    .font(.luminousBody)
                    .luminousBodyStyle()
            }
        }

        LuminousAccentCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Gold Accent Card")
                    .font(.luminousTitle2)
                    .luminousHeaderStyle()
                Text("For highlighted content and CTAs.")
                    .font(.luminousBody)
                    .luminousBodyStyle()
            }
        }

        LuminousGlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Glass Card")
                    .font(.luminousTitle2)
                Text("Native material, translucent beauty.")
                    .font(.luminousBody)
            }
        }
    }
    .padding()
    .background(Color.luminousWarmWhite)
}
