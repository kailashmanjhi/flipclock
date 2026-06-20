import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ClockViewModel()
    @StateObject private var settings = AppSettings.shared
    
    @State private var showControls = false
    @State private var colonOpacity = 1.0
    @State private var hoverTimer: Timer?
    @State private var isHoveringControlBar = false
    
    var body: some View {
        let theme = ClockTheme(rawValue: settings.selectedTheme) ?? .minimalDark
        
        GeometryReader { geometry in
            ZStack {
                // Background Radial Gradient mapped to the theme
                RadialGradient(
                    gradient: Gradient(colors: theme.gradientBackground),
                    center: .center,
                    startRadius: 20,
                    endRadius: max(geometry.size.width, geometry.size.height)
                )
                .ignoresSafeArea()
                
                // Clock & Date Container
                VStack(spacing: 0) {
                    Spacer()
                    
                    let clockLayout = calculateLayout(for: geometry.size)
                    
                    HStack(spacing: clockLayout.digitGap) {
                        // Hours
                        HStack(spacing: clockLayout.cardGap) {
                            FlipDigitView(digit: viewModel.hourDigit1, width: clockLayout.cardWidth, height: clockLayout.cardHeight, fontSize: clockLayout.fontSize, theme: theme)
                            FlipDigitView(digit: viewModel.hourDigit2, width: clockLayout.cardWidth, height: clockLayout.cardHeight, fontSize: clockLayout.fontSize, theme: theme)
                        }
                        
                        // Hour-Minute Colon
                        ColonView(cardHeight: clockLayout.cardHeight, opacity: colonOpacity, theme: theme)
                            .padding(.horizontal, clockLayout.colonPadding)
                        
                        // Minutes
                        HStack(spacing: clockLayout.cardGap) {
                            FlipDigitView(digit: viewModel.minuteDigit1, width: clockLayout.cardWidth, height: clockLayout.cardHeight, fontSize: clockLayout.fontSize, theme: theme)
                            FlipDigitView(digit: viewModel.minuteDigit2, width: clockLayout.cardWidth, height: clockLayout.cardHeight, fontSize: clockLayout.fontSize, theme: theme)
                        }
                        
                        // Optional Seconds
                        if settings.showSeconds {
                            // Minute-Second Colon
                            ColonView(cardHeight: clockLayout.cardHeight, opacity: colonOpacity, theme: theme)
                                .padding(.horizontal, clockLayout.colonPadding)
                            
                            HStack(spacing: clockLayout.cardGap) {
                                FlipDigitView(digit: viewModel.secondDigit1, width: clockLayout.cardWidth, height: clockLayout.cardHeight, fontSize: clockLayout.fontSize, theme: theme)
                                FlipDigitView(digit: viewModel.secondDigit2, width: clockLayout.cardWidth, height: clockLayout.cardHeight, fontSize: clockLayout.fontSize, theme: theme)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Current time is \(viewModel.hourDigit1)\(viewModel.hourDigit2) hours, \(viewModel.minuteDigit1)\(viewModel.minuteDigit2) minutes" + (settings.showSeconds ? ", \(viewModel.secondDigit1)\(viewModel.secondDigit2) seconds" : ""))
                    
                    // Optional Calendar Date display
                    if settings.showDate {
                        Text(viewModel.dateString)
                            .font(.system(size: clockLayout.cardHeight * 0.15, weight: .bold, design: .rounded))
                            .foregroundColor(theme.dateTextColor)
                            .padding(.top, clockLayout.cardHeight * 0.18)
                            .shadow(color: theme.glowColor, radius: theme.glowColor == .clear ? 0 : 4, x: 0, y: 0)
                            .transition(.opacity.combined(with: .scale))
                    }
                    
                    Spacer()
                    
                    // Spacer buffer to push clock content above controls
                    Color.clear
                        .frame(height: 55)
                }
                .animation(settings.reduceMotion ? .none : .spring(response: 0.42, dampingFraction: 0.82), value: settings.showDate)
                
                // Floating settings bar (glassmorphic, fades in on hover)
                VStack {
                    Spacer()
                    
                    if showControls {
                        settingsBar
                            .transition(.opacity)
                            .padding(.bottom, 16)
                            .onHover { hovering in
                                isHoveringControlBar = hovering
                                if hovering {
                                    cancelHoverTimer()
                                    withAnimation(settings.reduceMotion ? .none : .spring(response: 0.3, dampingFraction: 0.8)) {
                                        showControls = true
                                    }
                                } else {
                                    resetHoverTimer()
                                }
                            }
                    }
                }
            }
            .background(WindowAccessor(alwaysOnTop: settings.alwaysOnTop, deskClockMode: settings.deskClockMode))
            .onContinuousHover { phase in
                switch phase {
                case .active(_):
                    if !showControls {
                        withAnimation(settings.reduceMotion ? .none : .spring(response: 0.3, dampingFraction: 0.8)) {
                            showControls = true
                        }
                    }
                    resetHoverTimer()
                case .ended:
                    if !isHoveringControlBar {
                        cancelHoverTimer()
                        withAnimation(settings.reduceMotion ? .none : .easeInOut(duration: 0.3)) {
                            showControls = false
                        }
                    }
                }
            }
            .onDisappear {
                cancelHoverTimer()
            }
        }
        // Micro-animation for colon blinking synchronized with seconds change
        .onChange(of: viewModel.secondDigit2) { _ in
            guard !settings.reduceMotion else {
                colonOpacity = 1.0
                return
            }
            withAnimation(.easeInOut(duration: 0.15)) {
                colonOpacity = 0.2
            }
            withAnimation(.easeInOut(duration: 0.15).delay(0.15)) {
                colonOpacity = 1.0
            }
        }
    }
    
    private func resetHoverTimer() {
        hoverTimer?.invalidate()
        if isHoveringControlBar { return }
        hoverTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: false) { _ in
            withAnimation(settings.reduceMotion ? .none : .easeInOut(duration: 0.3)) {
                showControls = false
            }
        }
    }
    
    private func cancelHoverTimer() {
        hoverTimer?.invalidate()
        hoverTimer = nil
    }
    
    // Floating Settings Controls Panel
    private var settingsBar: some View {
        HStack(spacing: 12) {
            // Toggles using helper method
            toggleButton(title: "24H", isOn: settings.use24HourTime) {
                settings.use24HourTime.toggle()
            }
            
            toggleButton(title: "Seconds", isOn: settings.showSeconds) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    settings.showSeconds.toggle()
                }
            }
            
            toggleButton(title: "Date", isOn: settings.showDate) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    settings.showDate.toggle()
                }
            }
            
            toggleButton(title: "Float", isOn: settings.alwaysOnTop) {
                settings.alwaysOnTop.toggle()
            }
            
            toggleButton(title: "Reduce Motion", isOn: settings.reduceMotion) {
                settings.reduceMotion.toggle()
            }
            
            Divider()
                .frame(height: 14)
                .background(Color.white.opacity(0.25))
            
            // Theme selector dots
            HStack(spacing: 8) {
                ForEach(ClockTheme.allCases, id: \.rawValue) { t in
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            settings.selectedTheme = t.rawValue
                        }
                    }) {
                        Circle()
                            .fill(t.dotColor)
                            .frame(width: 14, height: 14)
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: settings.selectedTheme == t.rawValue ? 1.5 : 0)
                                    .scaleEffect(settings.selectedTheme == t.rawValue ? 1.3 : 1.0)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(t.displayName) theme")
                    .accessibilityAddTraits(settings.selectedTheme == t.rawValue ? [.isSelected, .isButton] : [.isButton])
                    .help(t.displayName)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.4), radius: 15, x: 0, y: 8)
        )
    }
    
    // Tiny reusable toggle button styling helper
    private func toggleButton(title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundColor(isOn ? Color.black : Color.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(isOn ? Color.white : Color.white.opacity(0.12))
                .cornerRadius(6)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
    
    // Layout struct representing calculated sizing
    private struct LayoutConfig {
        let cardWidth: CGFloat
        let cardHeight: CGFloat
        let fontSize: CGFloat
        let cardGap: CGFloat
        let digitGap: CGFloat
        let colonPadding: CGFloat
    }
    
    // Calculate layout sizing based on window size
    private func calculateLayout(for size: CGSize) -> LayoutConfig {
        let horizontalPadding: CGFloat = 80
        let verticalPadding: CGFloat = 80
        
        let availableWidth = max(200, size.width - horizontalPadding)
        
        // Defensive sizing: reduce available height when showing the date and accounting for bottom spacer to prevent clipping
        let extraHeightOffset: CGFloat = (settings.showDate ? 45 : 0) + 55
        let availableHeight = max(100, size.height - verticalPadding - extraHeightOffset)
        
        let relativeWidthUnits: CGFloat = settings.showSeconds ? 7.8 : 5.0
        let cardHeightRatio: CGFloat = 1.52
        
        let cardWidthByWidth = availableWidth / relativeWidthUnits
        let cardWidthByHeight = availableHeight / cardHeightRatio
        
        var cardWidth = min(cardWidthByWidth, cardWidthByHeight)
        
        // Cap the maximum card size to prevent the clock from becoming ridiculously large on large monitors
        let maxCardWidth: CGFloat = 180.0
        cardWidth = min(cardWidth, maxCardWidth)
        
        let cardHeight = cardWidth * cardHeightRatio
        
        return LayoutConfig(
            cardWidth: cardWidth,
            cardHeight: cardHeight,
            fontSize: cardHeight * 0.82,
            cardGap: cardWidth * 0.06,
            digitGap: cardWidth * 0.08,
            colonPadding: cardWidth * 0.12
        )
    }
}

// Colon dots UI component
struct ColonView: View {
    let cardHeight: CGFloat
    let opacity: Double
    let theme: ClockTheme
    
    var body: some View {
        VStack(spacing: cardHeight * 0.18) {
            Circle()
                .fill(theme.accentColor)
                .frame(width: cardHeight * 0.065, height: cardHeight * 0.065)
            Circle()
                .fill(theme.accentColor)
                .frame(width: cardHeight * 0.065, height: cardHeight * 0.065)
        }
        .frame(height: cardHeight)
        .opacity(opacity)
        // Glow effect
        .shadow(color: theme.glowColor, radius: theme.glowColor == .clear ? 0 : 5, x: 0, y: 0)
    }
}

// Reusable NSViewRepresentable window accessor to manage window levels and chrome dynamically
struct WindowAccessor: NSViewRepresentable {
    let alwaysOnTop: Bool
    let deskClockMode: Bool
    
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        // Wait until the view has been placed in the window hierarchy
        DispatchQueue.main.async {
            if let window = view.window {
                updateWindow(window)
            }
        }
        return view
    }
    
    func updateNSView(_ nsView: NSView, context: Context) {
        if let window = nsView.window {
            updateWindow(window)
        }
    }
    
    private func updateWindow(_ window: NSWindow) {
        window.isMovableByWindowBackground = true // Allow dragging the window from any background point
        
        // Desk Clock Mode: hide/show titlebar and window controls
        window.titleVisibility = deskClockMode ? .hidden : .visible
        window.titlebarAppearsTransparent = deskClockMode
        
        if let closeButton = window.standardWindowButton(.closeButton) {
            closeButton.isHidden = deskClockMode
        }
        if let minimizeButton = window.standardWindowButton(.miniaturizeButton) {
            minimizeButton.isHidden = deskClockMode
        }
        if let zoomButton = window.standardWindowButton(.zoomButton) {
            zoomButton.isHidden = deskClockMode
        }
        
        // Prevent setting level during fullscreen to avoid breaking transition animations
        if window.styleMask.contains(.fullScreen) {
            window.level = .normal
        } else {
            window.level = alwaysOnTop ? .floating : .normal
        }
    }
}
