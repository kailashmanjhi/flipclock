import SwiftUI

struct FlipCardView: View {
    let digit: String
    let half: CardHalf
    let width: CGFloat
    let height: CGFloat
    let fontSize: CGFloat
    let theme: ClockTheme
    
    var body: some View {
        ZStack {
            // Card background structure mapped to theme gradients
            RoundedRectangle(cornerRadius: width * 0.12)
                .fill(
                    LinearGradient(
                        colors: theme.cardBackground(half: half),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: width, height: height)
                .overlay(
                    RoundedRectangle(cornerRadius: width * 0.12)
                        .stroke(
                            LinearGradient(
                                colors: theme.cardStroke(half: half),
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 1.5
                        )
                )
            
            // Digit Text with theme text color, standard shadow, and optional neon glow
            Text(digit)
                .font(.system(size: fontSize, weight: .bold, design: .monospaced))
                .foregroundColor(theme.textColor)
                .shadow(color: theme.shadowColor, radius: 3, x: 0, y: 3)
                .shadow(color: theme.glowColor, radius: theme.glowColor == .clear ? 0 : 5, x: 0, y: 0)
                .frame(width: width, height: height)
        }
        // Clip to show only the top/bottom half based on container size
        .frame(width: width, height: height / 2, alignment: half == .top ? .top : .bottom)
        .clipped()
    }
}
