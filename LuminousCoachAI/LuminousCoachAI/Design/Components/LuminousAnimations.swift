import SwiftUI

// MARK: - Luminous Animation Constants
// Purposeful, subtle — no bouncing or flashy entrances.
// Respect Reduce Motion accessibility setting.

enum LuminousAnimation {
    /// Standard transition — 0.3s ease-in-out
    static let standard = Animation.easeInOut(duration: 0.3)

    /// Gentle transition for content appearing
    static let gentle = Animation.easeOut(duration: 0.4)

    /// Quick response for interactions
    static let quick = Animation.easeInOut(duration: 0.15)

    /// Slow, ambient animation for progress arcs
    static let ambient = Animation.easeInOut(duration: 0.8)

    /// Score update animation — growth feel
    static let scoreGrowth = Animation.easeOut(duration: 0.6)
}

// MARK: - Pulsing Gold Glow (Loading State)
struct LuminousGlowModifier: ViewModifier {
    @State private var glowing = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .shadow(
                color: Color.luminousGold.opacity(glowing ? 0.6 : 0.2),
                radius: glowing ? 20 : 8,
                x: 0,
                y: 0
            )
            .onAppear {
                if !reduceMotion {
                    withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                        glowing = true
                    }
                }
            }
    }
}

// MARK: - Fade In Modifier
struct LuminousFadeIn: ViewModifier {
    @State private var appeared = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let delay: Double

    func body(content: Content) -> some View {
        content
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared || reduceMotion ? 0 : 12)
            .onAppear {
                let animation = reduceMotion
                    ? Animation.linear(duration: 0.1)
                    : LuminousAnimation.gentle.delay(delay)
                withAnimation(animation) {
                    appeared = true
                }
            }
    }
}

// MARK: - Shimmer Effect for Loading
struct LuminousShimmer: ViewModifier {
    @State private var phase: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geometry in
                    LinearGradient(
                        colors: [
                            Color.clear,
                            Color.luminousGold.opacity(reduceMotion ? 0 : 0.15),
                            Color.clear
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: geometry.size.width * 0.6)
                    .offset(x: phase * geometry.size.width * 1.6 - geometry.size.width * 0.3)
                    .onAppear {
                        if !reduceMotion {
                            withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                                phase = 1
                            }
                        }
                    }
                }
            )
            .clipped()
    }
}

extension View {
    func luminousGlow() -> some View {
        modifier(LuminousGlowModifier())
    }

    func luminousFadeIn(delay: Double = 0) -> some View {
        modifier(LuminousFadeIn(delay: delay))
    }

    func luminousShimmer() -> some View {
        modifier(LuminousShimmer())
    }
}
