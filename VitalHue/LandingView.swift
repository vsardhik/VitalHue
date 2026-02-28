//
//  LandingView.swift
//  VitalHue — iOS 26 Edition
//

import SwiftUI

struct LandingView: View {
    let onGetStarted: () -> Void

    @State private var appear    = false
    @State private var glow      = false
    @State private var floatY:   CGFloat = 0
    @State private var isLoading = false

    var body: some View {
        ZStack {
            // ── Deep background ───────────────────────────────────────
            Color(hex: "#07080f").ignoresSafeArea()
            LinearGradient(
                colors: [Color(hex: "#0d1b4b").opacity(0.7), Color(hex: "#1a0533").opacity(0.5)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ).ignoresSafeArea()

            // ── Ambient orbs ──────────────────────────────────────────
            ZStack {
                Circle().fill(Color(hex: "#4338ca").opacity(0.22)).frame(width: 400).blur(radius: 85).offset(x: -90, y: -180)
                Circle().fill(Color(hex: "#7c3aed").opacity(0.16)).frame(width: 300).blur(radius: 65).offset(x: 110, y:  80)
                Circle().fill(Color(hex: "#ec4899").opacity(0.12)).frame(width: 220).blur(radius: 55).offset(x:  40, y: 280)
            }

            VStack(spacing: 0) {
                Spacer()

                // ── Logo ──────────────────────────────────────────────
                VStack(spacing: 18) {
                    ZStack {
                        Circle()
                            .fill(LinearGradient(
                                colors: [Color(hex: "#6366f1"), Color(hex: "#a855f7"), Color(hex: "#ec4899")],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ))
                            .frame(width: 92, height: 92)
                            .shadow(color: Color(hex: "#6366f1").opacity(glow ? 0.7 : 0.35), radius: glow ? 36 : 16)

                        Image(systemName: "heart.fill")
                            .font(.system(size: 40, weight: .bold))
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(.white)
                            .offset(y: floatY)
                    }
                    .scaleEffect(appear ? 1 : 0.45)
                    .animation(.spring(response: 0.7, dampingFraction: 0.6).delay(0.1), value: appear)

                    VStack(spacing: 7) {
                        Text("VitalHue")
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .foregroundStyle(LinearGradient(
                                colors: [.white, Color(hex: "#c4b5fd")],
                                startPoint: .leading, endPoint: .trailing
                            ))
                        Text("Wellness, beautifully visualised")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.50))
                    }
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 18)
                    .animation(.easeOut(duration: 0.6).delay(0.25), value: appear)
                }

                Spacer().frame(height: 56)

                // ── Feature rows ──────────────────────────────────────
                VStack(spacing: 14) {
                    featureRow(symbol: "figure.walk",          color: Color(hex: "#22d3ee"),
                               title: "Smart Step Tracking",   sub: "Tuned for Indian daily health goals")
                    featureRow(symbol: "moon.stars.fill",      color: Color(hex: "#818cf8"),
                               title: "Sleep Insights",        sub: "Understand your rest patterns deeply")
                    featureRow(symbol: "waveform.path.ecg",    color: Color(hex: "#f472b6"),
                               title: "Live Heart Rate",       sub: "Real-time wellness state detection")
                }
                .padding(.horizontal, 24)
                .opacity(appear ? 1 : 0)
                .offset(y: appear ? 0 : 28)
                .animation(.easeOut(duration: 0.65).delay(0.4), value: appear)

                Spacer()

                // ── CTA ───────────────────────────────────────────────
                VStack(spacing: 14) {
                    Button {
                        isLoading = true
                        onGetStarted()
                    } label: {
                        HStack(spacing: 10) {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(.circular)
                                    .tint(.white)
                                    .scaleEffect(0.85)
                            } else {
                                Image(systemName: "heart.text.clipboard.fill")
                                    .font(.system(size: 17, weight: .semibold))
                                    .symbolRenderingMode(.hierarchical)
                            }
                            Text(isLoading ? "Connecting…" : "Connect Health Data")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 19)
                        .background {
                            Capsule()
                                .fill(LinearGradient(
                                    colors: [Color(hex: "#6366f1"), Color(hex: "#a855f7")],
                                    startPoint: .leading, endPoint: .trailing
                                ))
                                .shadow(color: Color(hex: "#6366f1").opacity(0.55), radius: 22, y: 9)
                        }
                    }
                    .buttonStyle(SpringButtonStyle())
                    .disabled(isLoading)

                    HStack(spacing: 5) {
                        Image(systemName: "lock.shield.fill")
                            .font(.system(size: 12))
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(.white.opacity(0.35))
                        Text("Securely synced with Apple Health. Never shared.")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.white.opacity(0.35))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 52)
                .opacity(appear ? 1 : 0)
                .offset(y: appear ? 0 : 18)
                .animation(.easeOut(duration: 0.55).delay(0.6), value: appear)
            }
        }
        .onAppear {
            appear = true
            withAnimation(.easeInOut(duration: 2.8).repeatForever(autoreverses: true)) {
                glow  = true; floatY = -7
            }
        }
    }

    private func featureRow(symbol: String, color: Color, title: String, sub: String) -> some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(color.opacity(0.14))
                    .frame(width: 52, height: 52)
                Image(systemName: symbol)
                    .font(.system(size: 22, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(color)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 16, weight: .semibold, design: .rounded)).foregroundStyle(.white)
                Text(sub).font(.system(size: 13)).foregroundStyle(.white.opacity(0.42))
            }
            Spacer()
        }
        .padding(16)
        .background {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                )
        }
    }
}
