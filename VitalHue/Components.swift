//
//  Components.swift
//  VitalHue
//
//  Reusable UI components — all preview safe
//

import SwiftUI

// MARK: - Animated Gradient Background

struct AnimatedGradientBackground: View {
    let colors: [Color]
    @State private var animate = false

    var body: some View {
        LinearGradient(
            colors: colors,
            startPoint: animate ? .topLeading : .bottomLeading,
            endPoint:   animate ? .bottomTrailing : .topTrailing
        )
        .ignoresSafeArea()
        .animation(.easeInOut(duration: 3).repeatForever(autoreverses: true), value: animate)
        .onAppear { animate = true }
    }
}

// MARK: - Pulse Circle

struct PulseCircle: View {
    let speed: Double
    @State private var pulsing = false

    var body: some View {
        ZStack {
            // Outer glow ring
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.white.opacity(0.25), Color.clear],
                        center: .center,
                        startRadius: 60,
                        endRadius: 110
                    )
                )
                .frame(width: 220, height: 220)
                .scaleEffect(pulsing ? 1.15 : 1.0)
                .opacity(pulsing ? 0.5 : 0.85)

            // Main circle
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.white.opacity(0.75), Color.white.opacity(0.25)],
                        center: .center,
                        startRadius: 10,
                        endRadius: 80
                    )
                )
                .frame(width: 160, height: 160)
                .scaleEffect(pulsing ? 1.06 : 1.0)

            // Core
            Circle()
                .fill(Color.white)
                .frame(width: 38, height: 38)
                .scaleEffect(pulsing ? 1.12 : 1.0)
        }
        .onAppear { startPulse() }
        .onChange(of: speed) { oldValue, newValue in
            pulsing = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { startPulse() }
        }
    }

    private func startPulse() {
        withAnimation(.easeInOut(duration: speed).repeatForever(autoreverses: true)) {
            pulsing = true
        }
    }
}

// MARK: - Progress Ring

struct ProgressRing: View {
    let progress: Double
    private let size: CGFloat    = 62
    private let lineWidth: CGFloat = 7

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.2), lineWidth: lineWidth)
                .frame(width: size, height: size)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color.white, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .frame(width: size, height: size)
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 1.0, dampingFraction: 0.75), value: progress)
        }
    }
}

// MARK: - Glass Card

struct GlassCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(20)
            .background(.ultraThinMaterial)
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.12), radius: 10, x: 0, y: 5)
    }
}

// MARK: - Stats Card

struct StatsCard: View {
    let icon: String
    let value: String
    let progress: Double

    init(icon: String, value: String, progress: Double = 0) {
        self.icon     = icon
        self.value    = value
        self.progress = progress
    }

    var body: some View {
        GlassCard {
            HStack(spacing: 16) {
                if progress > 0 {
                    ProgressRing(progress: progress)
                } else {
                    Image(systemName: icon)
                        .font(.system(size: 28))
                        .foregroundColor(.white)
                        .frame(width: 62, height: 62)
                }

                Text(value)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)

                Spacer()
            }
        }
    }
}
