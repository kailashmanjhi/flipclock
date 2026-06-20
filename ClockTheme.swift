import SwiftUI

enum CardHalf {
    case top
    case bottom
}

enum ClockTheme: String, CaseIterable {
    case minimalDark = "minimalDark"
    case minimalLight = "minimalLight"
    case matrix = "matrix"
    case retroAmber = "retroAmber"
    case neonBlue = "neonBlue"
    
    var displayName: String {
        switch self {
        case .minimalDark: return "Minimal Dark"
        case .minimalLight: return "Minimal Light"
        case .matrix: return "Matrix"
        case .retroAmber: return "Retro Amber"
        case .neonBlue: return "Neon Blue"
        }
    }
    
    // Background radial gradient colors
    var gradientBackground: [Color] {
        switch self {
        case .minimalLight:
            return [Color(hex: "#F4F4F6"), Color(hex: "#E4E4E8")]
        case .matrix:
            return [Color(hex: "#000000"), Color(hex: "#000000")]
        case .retroAmber:
            return [Color(hex: "#0C0601"), Color(hex: "#030100")]
        case .neonBlue:
            return [Color(hex: "#010512"), Color(hex: "#000104")]
        case .minimalDark:
            return [Color(white: 0.16), Color(white: 0.05)]
        }
    }
    
    // Card background gradient colors for top/bottom halves
    func cardBackground(half: CardHalf) -> [Color] {
        switch self {
        case .minimalLight:
            return half == .top ? [Color(white: 1.0), Color(white: 0.94)] : [Color(white: 0.94), Color(white: 0.90)]
        case .matrix:
            return half == .top ? [Color(hex: "#050B05"), Color(hex: "#020402")] : [Color(hex: "#020402"), Color(hex: "#000000")]
        case .retroAmber:
            return half == .top ? [Color(hex: "#160F06"), Color(hex: "#0C0601")] : [Color(hex: "#0C0601"), Color(hex: "#050300")]
        case .neonBlue:
            return half == .top ? [Color(hex: "#050C1F"), Color(hex: "#010512")] : [Color(hex: "#010512"), Color(hex: "#00020A")]
        case .minimalDark:
            return half == .top ? [Color(white: 0.16), Color(white: 0.10)] : [Color(white: 0.10), Color(white: 0.06)]
        }
    }
    
    // Card outer border stroke gradient colors
    func cardStroke(half: CardHalf) -> [Color] {
        switch self {
        case .minimalLight:
            return half == .top ? [Color(white: 0.88), Color(white: 0.82)] : [Color(white: 0.82), Color(white: 0.76)]
        case .matrix:
            return half == .top ? [Color(hex: "#0A140A"), Color(hex: "#050A05")] : [Color(hex: "#050A05"), Color(hex: "#020402")]
        case .retroAmber:
            return half == .top ? [Color(hex: "#2C1B0B"), Color(hex: "#160F06")] : [Color(hex: "#160F06"), Color(hex: "#0B0703")]
        case .neonBlue:
            return half == .top ? [Color(hex: "#0A1738"), Color(hex: "#050C1F")] : [Color(hex: "#050C1F"), Color(hex: "#020612")]
        case .minimalDark:
            return half == .top ? [Color(white: 0.28), Color(white: 0.12)] : [Color(white: 0.12), Color(white: 0.08)]
        }
    }
    
    // Core digit text color
    var textColor: Color {
        switch self {
        case .minimalLight: return Color(white: 0.15)
        case .matrix: return Color(hex: "#00FF41")
        case .retroAmber: return Color(hex: "#FFB000")
        case .neonBlue: return Color(hex: "#00DFFF")
        case .minimalDark: return .white
        }
    }
    
    // Core accent color (used for colons and highlight highlights)
    var accentColor: Color {
        switch self {
        case .matrix: return Color(hex: "#00FF41")
        case .retroAmber: return Color(hex: "#FFB000")
        case .neonBlue: return Color(hex: "#00DFFF")
        case .minimalLight: return Color(hex: "#007AFF") // Apple blue for light mode
        case .minimalDark: return .white
        }
    }
    
    // Divider core line color
    var dividerColor: Color {
        switch self {
        case .minimalLight: return Color.black.opacity(0.04)
        case .matrix: return Color(hex: "#00FF41").opacity(0.3)
        case .retroAmber: return Color(hex: "#FFB000").opacity(0.3)
        case .neonBlue: return Color(hex: "#00DFFF").opacity(0.3)
        case .minimalDark: return .black
        }
    }
    
    // Card drop shadow color
    var shadowColor: Color {
        switch self {
        case .minimalLight: return Color.black.opacity(0.12)
        default: return Color.black.opacity(0.55)
        }
    }
    
    // Highlight glow color for colon dots and lit text shadow
    var glowColor: Color {
        switch self {
        case .matrix: return Color(hex: "#00FF41").opacity(0.20)
        case .retroAmber: return Color(hex: "#FFB000").opacity(0.45)
        case .neonBlue: return Color(hex: "#00DFFF").opacity(0.35)
        default: return .clear
        }
    }
    
    // Bottom calendar date text color
    var dateTextColor: Color {
        switch self {
        case .minimalLight: return Color(white: 0.40)
        case .matrix: return Color(hex: "#00FF41").opacity(0.85)
        case .retroAmber: return Color(hex: "#FFB000").opacity(0.85)
        case .neonBlue: return Color(hex: "#00DFFF").opacity(0.85)
        case .minimalDark: return Color(white: 0.65)
        }
    }
    
    // Menu dot selectors color
    var dotColor: Color {
        switch self {
        case .minimalDark: return .white
        case .minimalLight: return Color(white: 0.22)
        case .matrix: return Color(hex: "#00FF41")
        case .retroAmber: return Color(hex: "#FFB000")
        case .neonBlue: return Color(hex: "#00DFFF")
        }
    }
}

// Color parsing utility extension
extension Color {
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
