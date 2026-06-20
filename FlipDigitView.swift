import SwiftUI

struct FlipDigitView: View {
    let digit: String
    let width: CGFloat
    let height: CGFloat
    let fontSize: CGFloat
    let theme: ClockTheme
    
    @State private var currentDisplayDigit: String = "0"
    @State private var oldDigit: String = "0"
    @State private var progress: CGFloat = 1.0
    
    // Constant for the divider thickness
    private let dividerHeight: CGFloat = 1.5
    
    var body: some View {
        ZStack {
            if AppSettings.shared.reduceMotion {
                // REDUCE MOTION: Crossfade transition between static card halves
                ZStack {
                    // Previous digit card layout (fades out)
                    VStack(spacing: dividerHeight) {
                        FlipCardView(digit: oldDigit, half: .top, width: width, height: height, fontSize: fontSize, theme: theme)
                        FlipCardView(digit: oldDigit, half: .bottom, width: width, height: height, fontSize: fontSize, theme: theme)
                    }
                    .opacity(max(0, 1.0 - progress))
                    
                    // Target digit card layout (fades in)
                    VStack(spacing: dividerHeight) {
                        FlipCardView(digit: currentDisplayDigit, half: .top, width: width, height: height, fontSize: fontSize, theme: theme)
                        FlipCardView(digit: currentDisplayDigit, half: .bottom, width: width, height: height, fontSize: fontSize, theme: theme)
                    }
                    .opacity(min(1.0, progress))
                    
                    // Central physical hinge slot overlay
                    VStack(spacing: 0) {
                        Rectangle()
                            .fill(Color.black.opacity(theme == .minimalLight ? 0.10 : 0.6))
                            .frame(width: width, height: 1)
                        Rectangle()
                            .fill(theme.dividerColor)
                            .frame(width: width, height: dividerHeight)
                        Rectangle()
                            .fill(Color.white.opacity(theme == .minimalLight ? 0.25 : 0.15))
                            .frame(width: width, height: 1)
                    }
                }
            } else {
                // NORMAL MOTION: 3D mechanical split-flap fold animation
                ZStack {
                    // 1. BACKDROP (Static top half of new digit, bottom half of old digit)
                    VStack(spacing: dividerHeight) {
                        FlipCardView(digit: currentDisplayDigit, half: .top, width: width, height: height, fontSize: fontSize, theme: theme)
                        FlipCardView(digit: oldDigit, half: .bottom, width: width, height: height, fontSize: fontSize, theme: theme)
                            .overlay(
                                Color.black.opacity(max(0, (1.0 - progress) * 0.4))
                            )
                    }
                    
                    // 2. FLIPPING FLAPS (Dynamic 3D folds)
                    ZStack {
                        // Top flap (folds down from 0 to -90 deg)
                        VStack(spacing: 0) {
                            FlipCardView(digit: oldDigit, half: .top, width: width, height: height, fontSize: fontSize, theme: theme)
                                .overlay(
                                    Color.black.opacity(min(1.0, progress * 2.0) * 0.65)
                                )
                                .rotation3DEffect(
                                    .degrees(-progress * 89.9),
                                    axis: (x: 1, y: 0, z: 0),
                                    anchor: .bottom,
                                    perspective: 0.35
                                )
                                .opacity(progress < 0.5 ? 1.0 : 0.0)
                            
                            Spacer(minLength: 0)
                        }
                        
                        // Bottom flap (folds down from 90 to 0 deg)
                        VStack(spacing: 0) {
                            Spacer(minLength: 0)
                            
                            FlipCardView(digit: currentDisplayDigit, half: .bottom, width: width, height: height, fontSize: fontSize, theme: theme)
                                .overlay(
                                    Color.black.opacity(min(1.0, (1.0 - progress) * 2.0) * 0.65)
                                )
                                .rotation3DEffect(
                                    .degrees((1.0 - progress) * 89.9),
                                    axis: (x: 1, y: 0, z: 0),
                                    anchor: .top,
                                    perspective: 0.35
                                )
                                .opacity(progress >= 0.5 ? 1.0 : 0.0)
                        }
                    }
                    .frame(height: height + dividerHeight)
                    
                    // 3. CENTER HIGHLIGHT/GAP OVERLAY (Skeuomorphic Hinge Slot)
                    VStack(spacing: 0) {
                        Rectangle()
                            .fill(Color.black.opacity(theme == .minimalLight ? 0.10 : 0.6))
                            .frame(width: width, height: 1)
                        Rectangle()
                            .fill(theme.dividerColor)
                            .frame(width: width, height: dividerHeight)
                        Rectangle()
                            .fill(Color.white.opacity(theme == .minimalLight ? 0.25 : 0.15))
                            .frame(width: width, height: 1)
                    }
                }
            }
        }
        .frame(width: width, height: height + dividerHeight)
        .onAppear {
            currentDisplayDigit = digit
            oldDigit = digit
            progress = 1.0
        }
        .onChange(of: digit) { newValue in
            guard newValue != currentDisplayDigit else { return }
            
            oldDigit = currentDisplayDigit
            currentDisplayDigit = newValue
            
            if AppSettings.shared.reduceMotion {
                // Crossfade animation for reduced motion accessibility
                progress = 0.0
                withAnimation(.easeInOut(duration: 0.25)) {
                    progress = 1.0
                }
            } else {
                // Standard snappy mechanical flip animation (settles around 0.45s)
                progress = 0.0
                withAnimation(.spring(response: 0.45, dampingFraction: 0.72, blendDuration: 0)) {
                    progress = 1.0
                }
            }
        }
    }
}
