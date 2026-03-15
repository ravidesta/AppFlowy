import SwiftUI

// MARK: - Luminous Button Styles

struct LuminousPrimaryButtonStyle: ButtonStyle {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.luminousButton)
            .foregroundStyle(Color.luminousWarmWhite)
            .padding(.horizontal, 28)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(
                        isEnabled
                            ? Color.luminousGoldGradient
                            : LinearGradient(
                                colors: [Color.gray.opacity(0.5)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                    )
                    .shadow(
                        color: isEnabled
                            ? Color.luminousGold.opacity(configuration.isPressed ? 0.1 : 0.3)
                            : Color.clear,
                        radius: configuration.isPressed ? 4 : 10,
                        x: 0,
                        y: configuration.isPressed ? 2 : 5
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct LuminousSecondaryButtonStyle: ButtonStyle {
    @Environment(\.colorScheme) private var colorScheme

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.luminousButton)
            .foregroundStyle(Color.luminousGold)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color.luminousGold.opacity(0.5), lineWidth: 1.5)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.luminousGold.opacity(configuration.isPressed ? 0.1 : 0.0))
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct LuminousGhostButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.luminousSubheadline)
            .foregroundStyle(Color.luminousGold)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color.luminousGold.opacity(configuration.isPressed ? 0.1 : 0.0))
            )
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Floating Action Button
struct LuminousFAB: View {
    let title: String
    let icon: String
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                Text(title)
                    .font(.luminousButton)
            }
            .foregroundStyle(Color.luminousWarmWhite)
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .background(
                Capsule()
                    .fill(Color.luminousGoldGradient)
                    .shadow(
                        color: Color.luminousGold.opacity(isHovered ? 0.5 : 0.3),
                        radius: isHovered ? 20 : 12,
                        x: 0,
                        y: isHovered ? 8 : 6
                    )
            )
            .scaleEffect(isHovered ? 1.05 : 1.0)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.2)) {
                isHovered = hovering
            }
        }
        .accessibilityLabel(title)
    }
}

extension ButtonStyle where Self == LuminousPrimaryButtonStyle {
    static var luminousPrimary: LuminousPrimaryButtonStyle { LuminousPrimaryButtonStyle() }
}

extension ButtonStyle where Self == LuminousSecondaryButtonStyle {
    static var luminousSecondary: LuminousSecondaryButtonStyle { LuminousSecondaryButtonStyle() }
}

extension ButtonStyle where Self == LuminousGhostButtonStyle {
    static var luminousGhost: LuminousGhostButtonStyle { LuminousGhostButtonStyle() }
}
