//
//  HomeView.swift
//  VitalHue — iOS 26.3
//
//  Redesigned: proper safe-area insets, larger hero (280pt rings),
//  breathing room between sections, no UNKNOWN flash,
//  iOS 26 liquid-glass cards with gradient borders.
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var vm: WellnessViewModel

    @State private var pulsing          = false
    @State private var ringAngle:       Double  = 0
    @State private var bgShift          = false
    @State private var cardsAppear      = false
    @State private var showCelebration  = false
    @State private var confettiScale:   CGFloat = 0

    // Don't show "UNKNOWN" label when we simply haven't got data yet
    private var displayState: WellnessState {
        vm.wellnessState
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                // ── Background ──────────────────────────────────────
                LinearGradient(
                    colors: displayState.gradientColors,
                    startPoint: bgShift ? .topLeading    : .bottomTrailing,
                    endPoint:   bgShift ? .bottomTrailing : .topLeading
                )
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 7).repeatForever(autoreverses: true), value: bgShift)

                // Bottom vignette
                LinearGradient(
                    colors: [.black.opacity(0.0), .black.opacity(0.40)],
                    startPoint: .top, endPoint: .bottom
                )
                .ignoresSafeArea()

                // ── Scroll content ──────────────────────────────────
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 0) {

                        // Dynamic Island / notch clearance
                        Spacer().frame(height: geo.safeAreaInsets.top + 20)

                        headerSection
                            .padding(.bottom, 32)

                        heroPulse
                            .padding(.bottom, 40)

                        statsGrid
                            .padding(.horizontal, 20)
                            .padding(.bottom, 18)

                        insightBanner
                            .padding(.horizontal, 20)
                            .padding(.bottom, 18)

                        if vm.stepsProgress >= 1.0 {
                            celebrationBanner
                                .padding(.horizontal, 20)
                                .padding(.bottom, 18)
                                .transition(.scale(scale: 0.94).combined(with: .opacity))
                        }

                        // Tab bar clearance
                        Spacer().frame(height: geo.safeAreaInsets.bottom + 96)
                    }
                }

                // Confetti overlay
                if showCelebration {
                    confettiBurst
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .allowsHitTesting(false)
                }
            }
        }
        .ignoresSafeArea(edges: .top)
        .onAppear { setupAnimations() }
        .onChange(of: vm.stepsCount)    { _, v in if v >= 10_000   { triggerConfetti() } }
        .onChange(of: vm.wellnessState) { _, s in
            if s == .energized { triggerConfetti() }
            restartPulse()
        }
    }

    // ──────────────────────────────────────────────────────────────
    // MARK: Header
    // ──────────────────────────────────────────────────────────────
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Home title
            Text("Home")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .padding(.bottom, 4)
            
            // Greeting section with proper spacing
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(timeGreeting())
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.70))
                    
                    if !vm.userName.isEmpty {
                        Text(vm.userName)
                            .font(.system(size: 22, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.90))
                    }
                }
                
                Spacer()
                
                // Live pill
                HStack(spacing: 6) {
                    Circle()
                        .fill(displayState.accentColor)
                        .frame(width: 8, height: 8)
                        .scaleEffect(pulsing ? 1.45 : 1.0)
                        .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: pulsing)
                    Text("LIVE")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.85))
                        .tracking(2)
                }
                .padding(.horizontal, 15)
                .padding(.vertical, 9)
                .background {
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .overlay(
                            Capsule().strokeBorder(
                                LinearGradient(
                                    colors: [.white.opacity(0.50), .white.opacity(0.10)],
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                        )
                        .shadow(color: .black.opacity(0.18), radius: 8, y: 3)
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
    }

    // ──────────────────────────────────────────────────────────────
    // MARK: Hero Pulse
    // ──────────────────────────────────────────────────────────────
    private var heroPulse: some View {
        VStack(spacing: 20) {
            ZStack {
                // Outer rotating arc (largest)
                Circle()
                    .stroke(
                        AngularGradient(
                            colors: [.clear, displayState.accentColor.opacity(0.65), displayState.accentColor.opacity(0.18), .clear],
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 1.8, lineCap: .round)
                    )
                    .frame(width: 290, height: 290)
                    .rotationEffect(.degrees(ringAngle))

                // 3 concentric breathe rings
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .stroke(displayState.accentColor.opacity(0.09 - Double(i) * 0.022), lineWidth: 1)
                        .frame(width: CGFloat(240 + i * 18), height: CGFloat(240 + i * 18))
                        .scaleEffect(pulsing ? 1.055 + Double(i) * 0.017 : 1.0)
                        .animation(
                            .easeInOut(duration: displayState.pulseSpeed)
                            .repeatForever(autoreverses: true)
                            .delay(Double(i) * 0.20),
                            value: pulsing
                        )
                }

                // Radial glow
                Circle()
                    .fill(RadialGradient(
                        colors: [displayState.accentColor.opacity(0.32), .clear],
                        center: .center, startRadius: 8, endRadius: 110
                    ))
                    .frame(width: 220, height: 220)
                    .scaleEffect(pulsing ? 1.12 : 0.88)
                    .animation(.easeInOut(duration: displayState.pulseSpeed).repeatForever(autoreverses: true), value: pulsing)

                // Liquid glass disc
                Circle()
                    .fill(.ultraThinMaterial)
                    .frame(width: 185, height: 185)
                    .overlay(
                        Circle().fill(LinearGradient(
                            colors: [.white.opacity(0.16), displayState.accentColor.opacity(0.22)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ))
                    )
                    .overlay(
                        Circle().strokeBorder(
                            LinearGradient(
                                colors: [.white.opacity(0.52), .white.opacity(0.08)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                    )
                    .shadow(color: displayState.accentColor.opacity(0.28), radius: 28, x: 0, y: 10)
                    .scaleEffect(pulsing ? 1.045 : 1.0)
                    .animation(.easeInOut(duration: displayState.pulseSpeed).repeatForever(autoreverses: true), value: pulsing)

                // Core content
                VStack(spacing: 5) {
                    Text(displayState.statusEmoji)
                        .font(.system(size: 42))

                    if vm.heartRate > 0 {
                        HStack(alignment: .lastTextBaseline, spacing: 2) {
                            Text("\(Int(vm.heartRate))")
                                .font(.system(size: 34, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                            Text("bpm")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundStyle(.white.opacity(0.55))
                        }
                    } else if vm.isAuthorized {
                        ProgressView()
                            .tint(.white.opacity(0.55))
                            .scaleEffect(0.75)
                            .padding(.vertical, 4)
                    }

                    Text(displayState.tag)
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.68))
                        .tracking(3)
                }
            }

            // Big state label
            Text(vm.isAuthorized && displayState == .unknown
                 ? "Syncing…"
                 : displayState.rawValue.uppercased())
                .font(.system(size: 36, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .tracking(4)
                .shadow(color: displayState.accentColor.opacity(0.60), radius: 14)
                .contentTransition(.numericText())
                .animation(.spring(response: 0.5, dampingFraction: 0.7), value: displayState)
        }
        .scaleEffect(cardsAppear ? 1.0 : 0.82)
        .opacity(cardsAppear ? 1.0 : 0.0)
        .animation(.spring(response: 0.65, dampingFraction: 0.72), value: cardsAppear)
    }

    // ──────────────────────────────────────────────────────────────
    // MARK: Stats Grid
    // ──────────────────────────────────────────────────────────────
    private var statsGrid: some View {
        LazyVGrid(
            columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)],
            spacing: 14
        ) {
            statCard(symbol: "figure.walk",   title: "Steps Today",  value: vm.stepsText,
                     sub: "Goal: 10,000",     progress: vm.stepsProgress,    color: Color(hex: "#22d3ee"))
            statCard(symbol: "moon.zzz.fill", title: "Sleep",        value: vm.sleepText,
                     sub: "Goal: 7.5 hrs",    progress: vm.sleepProgress,    color: Color(hex: "#818cf8"))
            statCard(symbol: "heart.fill",    title: "Heart Rate",   value: vm.heartRateText,
                     sub: "Latest reading",   progress: vm.heartRateProgress, color: Color(hex: "#f472b6"))
            statCard(symbol: "flame.fill",    title: "Progress",
                     value: vm.stepsProgress >= 1.0 ? "Goal Hit! 🎉" : "\(Int(vm.stepsProgress * 100))%",
                     sub: "Daily step goal",  progress: vm.stepsProgress,    color: Color(hex: "#fb923c"))
        }
        .opacity(cardsAppear ? 1 : 0)
        .offset(y: cardsAppear ? 0 : 30)
        .animation(.spring(response: 0.68, dampingFraction: 0.74).delay(0.15), value: cardsAppear)
    }

    private func statCard(symbol: String, title: String, value: String,
                           sub: String, progress: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Icon + arc row
            HStack(alignment: .center) {
                ZStack {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(color.opacity(0.18))
                        .frame(width: 38, height: 38)
                    Image(systemName: symbol)
                        .font(.system(size: 17, weight: .semibold))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(color)
                }
                Spacer()
                // Mini progress arc
                ZStack {
                    Circle()
                        .stroke(.white.opacity(0.10), lineWidth: 3.5)
                        .frame(width: 34, height: 34)
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(color, style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
                        .frame(width: 34, height: 34)
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(response: 1.2, dampingFraction: 0.7), value: progress)
                }
            }
            .padding(.bottom, 16)

            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.60)
                .padding(.bottom, 4)

            Text(title)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.52))
                .tracking(0.3)
                .padding(.bottom, 2)

            Text(sub)
                .font(.system(size: 11))
                .foregroundStyle(.white.opacity(0.30))
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .fill(displayState.cardTint)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [.white.opacity(0.24), .white.opacity(0.05)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(color: .black.opacity(0.22), radius: 14, x: 0, y: 6)
        }
    }

    // ──────────────────────────────────────────────────────────────
    // MARK: Insight Banner
    // ──────────────────────────────────────────────────────────────
    private var insightBanner: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(displayState.accentColor.opacity(0.16))
                    .frame(width: 54, height: 54)
                Image(systemName: "sparkles")
                    .font(.system(size: 23, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(displayState.accentColor)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text("TODAY'S INSIGHT")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.40))
                    .tracking(2.5)
                Text(displayState.insight)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(2)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 20)
        .background {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .fill(displayState.accentColor.opacity(0.07))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .strokeBorder(displayState.accentColor.opacity(0.28), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.18), radius: 12, y: 4)
        }
        .opacity(cardsAppear ? 1 : 0)
        .offset(y: cardsAppear ? 0 : 22)
        .animation(.spring(response: 0.68, dampingFraction: 0.74).delay(0.26), value: cardsAppear)
    }

    // ──────────────────────────────────────────────────────────────
    // MARK: Celebration Banner
    // ──────────────────────────────────────────────────────────────
    private var celebrationBanner: some View {
        HStack(spacing: 14) {
            Text("🎊").font(.system(size: 34))
            VStack(alignment: .leading, spacing: 4) {
                Text("10,000 Steps Achieved!")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(hex: "#fbbf24"))
                Text("You're a health champion today! Amazing effort.")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.70))
            }
            Spacer(minLength: 0)
            Image(systemName: "bolt.fill")
                .font(.system(size: 24, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(Color(hex: "#fbbf24"))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 18)
        .background {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(LinearGradient(
                    colors: [Color(hex: "#78350f").opacity(0.55), Color(hex: "#fbbf24").opacity(0.10)],
                    startPoint: .leading, endPoint: .trailing
                ))
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .strokeBorder(Color(hex: "#fbbf24").opacity(0.42), lineWidth: 1.5)
                )
        }
    }

    // ──────────────────────────────────────────────────────────────
    // MARK: Confetti
    // ──────────────────────────────────────────────────────────────
    private var confettiBurst: some View {
        ZStack {
            ForEach(0..<16, id: \.self) { i in
                let angle = Double(i) / 16.0 * .pi * 2
                Circle()
                    .fill([Color(hex: "#fbbf24"), Color(hex: "#f472b6"), Color(hex: "#22d3ee"), Color(hex: "#4ade80")][i % 4])
                    .frame(width: 11, height: 11)
                    .offset(x: cos(angle) * 145, y: sin(angle) * 145)
                    .scaleEffect(confettiScale)
                    .opacity(confettiScale > 0.85 ? max(0, 2 - Double(confettiScale)) : Double(confettiScale))
            }
            Text("🎉").font(.system(size: 76)).scaleEffect(confettiScale)
        }
        .animation(.spring(response: 0.48, dampingFraction: 0.55), value: confettiScale)
    }

    // ──────────────────────────────────────────────────────────────
    // MARK: Helpers
    // ──────────────────────────────────────────────────────────────
    private func setupAnimations() {
        bgShift = true
        withAnimation(.easeInOut(duration: displayState.pulseSpeed).repeatForever(autoreverses: true)) {
            pulsing = true
        }
        withAnimation(.linear(duration: 10).repeatForever(autoreverses: false)) {
            ringAngle = 360
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.spring(response: 0.65, dampingFraction: 0.72)) {
                cardsAppear = true
            }
        }
    }

    private func restartPulse() {
        pulsing = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            withAnimation(.easeInOut(duration: displayState.pulseSpeed).repeatForever(autoreverses: true)) {
                pulsing = true
            }
        }
    }

    private func triggerConfetti() {
        guard !showCelebration else { return }
        showCelebration = true
        confettiScale   = 0.22
        withAnimation(.spring(response: 0.48, dampingFraction: 0.52)) { confettiScale = 1.2 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation(.easeIn(duration: 0.35)) { confettiScale = 0 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { showCelebration = false }
        }
    }

    private func timeGreeting() -> String {
        switch Calendar.current.component(.hour, from: Date()) {
        case 0..<12:  return "Good Morning"
        case 12..<17: return "Good Afternoon"
        case 17..<21: return "Good Evening"
        default:      return "Good Night"
        }
    }
}
