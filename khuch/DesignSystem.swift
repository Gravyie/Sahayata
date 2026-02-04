import SwiftUI
import UIKit

// MARK: - Colors

extension Color {
    // Theme: Forest Glass
    static let themePrimary = Color(hex: "0B3D2E") // Deep Forest
    static let themeBackground = Color(hex: "F9F7F2") // Warm Bone
    static let themeSecondary = Color(hex: "32D74B") // Vibrant Mint (Action)
    static let themeAccent = Color(hex: "E9C46A") // Soft Gold (Premium)
    
    static let textPrimary = Color(hex: "051F17") // Very Dark Green (Almost Black)
    static let textSecondary = Color.gray
    static let borderThin = Color.black.opacity(0.1)
    
    // Hex Initializer
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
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

// MARK: - Fonts
extension Font {
    static let sahayataLogo = Font.system(size: 32, weight: .bold, design: .default)
    static let heroTitle = Font.system(size: 28, weight: .bold, design: .default)
    static let cardTitle = Font.system(size: 18, weight: .bold, design: .default)
    static let urgencyBadge = Font.system(size: 12, weight: .bold, design: .default)
}

// MARK: - View Modifiers

struct PrimaryButtonStyle: ButtonStyle {
    var isEnabled: Bool = true
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .semibold, design: .default))
            .foregroundColor(.white)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.black)
            .cornerRadius(0) // Sharp or slightly rounded? Req says "solid black button". Let's go with slightly rounded for modern feel, or 0 for brutalist. Let's stick onto 8 for a clean look, or maybe user meant "Block". Let's go with 8. 
            // Actually, "Wide, solid black button". Let's use 8.
            .cornerRadius(8)
            .opacity(configuration.isPressed || !isEnabled ? 0.7 : 1.0)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeOut(duration: 0.2), value: configuration.isPressed)
    }
}

struct ThinBorderFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding()
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.borderThin, lineWidth: 1)
            )
            .foregroundColor(.black)
    }
}

struct GlassCardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Material.ultraThin) // Glassmorphism
            .cornerRadius(20)
            .shadow(color: Color.themePrimary.opacity(0.1), radius: 10, x: 0, y: 5)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
            )
    }
}

struct SpringButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

extension View {
    func glassCard() -> some View {
        self.modifier(GlassCardStyle())
    }
}


