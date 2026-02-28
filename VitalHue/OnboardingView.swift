//
//  OnboardingView.swift
//  VitalHue
//
//  Created by GEU on 28/02/26.
//


//
//  OnboardingView.swift
//  VitalHue — Post-auth name & age onboarding
//

import SwiftUI

struct OnboardingView: View {
    @Binding var userName: String
    @Binding var userAge: String
    let onComplete: () -> Void

    @State private var step: Int = 0          // 0 = name, 1 = age
    @State private var nameInput: String = ""
    @State private var ageInput:  String = ""
    @State private var appear   = false
    @State private var shake    = false
    @FocusState private var focused: Bool

    private var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        switch h {
        case 0..<12: return "Good Morning 🌅"
        case 12..<17: return "Good Afternoon ☀️"
        case 17..<21: return "Good Evening 🌆"
        default:      return "Good Night 🌙"
        }
    }

    var body: some View {
        ZStack {
            // ── Background ──────────────────────────────────────────
            LinearGradient(
                colors: [Color(hex: "#0a0a1a"), Color(hex: "#12103a"), Color(hex: "#1a0d2e")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Ambient orbs
            ambientOrbs

            VStack(spacing: 0) {
                Spacer()

                // ── Step indicator ───────────────────────────────────
                stepIndicator
                    .padding(.bottom, 36)

                // ── Card ─────────────────────────────────────────────
                ZStack {
                    if step == 0 { nameCard.transition(.asymmetric(insertion: .push(from: .trailing), removal: .push(from: .leading))) }
                    if step == 1 { ageCard.transition(.asymmetric(insertion: .push(from: .trailing), removal: .push(from: .leading)))  }
                }
                .animation(.spring(response: 0.5, dampingFraction: 0.8), value: step)

                Spacer()
                Spacer()
            }
            .padding(.horizontal, 24)
        }
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.75)) { appear = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { focused = true }
        }
    }

    // MARK: - Ambient Orbs
    private var ambientOrbs: some View {
        ZStack {
            Circle().fill(Color(hex: "#4f46e5").opacity(0.20)).frame(width: 380).blur(radius: 90).offset(x: -90, y: -200)
            Circle().fill(Color(hex: "#7c3aed").opacity(0.15)).frame(width: 300).blur(radius: 70).offset(x: 100, y: 100)
            Circle().fill(Color(hex: "#db2777").opacity(0.10)).frame(width: 240).blur(radius: 60).offset(x: -30, y: 280)
        }
        .ignoresSafeArea()
    }

    // MARK: - Step Indicator
    private var stepIndicator: some View {
        HStack(spacing: 10) {
            ForEach(0..<2, id: \.self) { i in
                Capsule()
                    .fill(i == step
                          ? LinearGradient(colors: [Color(hex: "#7c6ff7"), Color(hex: "#a855f7")], startPoint: .leading, endPoint: .trailing)
                          : LinearGradient(colors: [Color.white.opacity(0.12), Color.white.opacity(0.12)], startPoint: .leading, endPoint: .trailing))
                    .frame(width: i == step ? 32 : 10, height: 10)
                    .animation(.spring(response: 0.4, dampingFraction: 0.7), value: step)
            }
        }
        .opacity(appear ? 1 : 0)
        .offset(y: appear ? 0 : 20)
    }

    // MARK: - Name Card
    private var nameCard: some View {
        liquidCard {
            VStack(spacing: 28) {
                // Icon
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [Color(hex: "#7c6ff7"), Color(hex: "#a855f7")], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 72, height: 72)
                        .shadow(color: Color(hex: "#7c6ff7").opacity(0.5), radius: 20)
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 36))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(.white)
                }

                VStack(spacing: 6) {
                    Text(greeting)
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.55))
                    Text("What's your name?")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                    Text("We'll personalise VitalHue just for you")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(.white.opacity(0.45))
                        .multilineTextAlignment(.center)
                }

                // Liquid Glass text field
                glassTextField(text: $nameInput, placeholder: "Enter your name", icon: "person.fill")
                    .focused($focused)

                // CTA
                Button {
                    let trimmed = nameInput.trimmingCharacters(in: .whitespaces)
                    if trimmed.isEmpty { withAnimation(.default) { shake = true }; return }
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { step = 1 }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { focused = true }
                } label: {
                    ctaLabel(title: "Continue", icon: "arrow.right")
                }
                .buttonStyle(SpringButtonStyle())
                .modifier(ShakeEffect(shakes: shake ? 2 : 0))
                .onChange(of: nameInput) { _, _ in shake = false }
            }
            .padding(28)
        }
        .scaleEffect(appear ? 1 : 0.92)
        .opacity(appear ? 1 : 0)
    }

    // MARK: - Age Card
    private var ageCard: some View {
        liquidCard {
            VStack(spacing: 28) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [Color(hex: "#0ea5e9"), Color(hex: "#7c6ff7")], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 72, height: 72)
                        .shadow(color: Color(hex: "#0ea5e9").opacity(0.45), radius: 20)
                    Image(systemName: "calendar.badge.clock")
                        .font(.system(size: 32))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(.white)
                }

                VStack(spacing: 6) {
                    Text("Hi, \(nameInput.trimmingCharacters(in: .whitespaces)) 👋")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("How old are you?")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("We adjust your health goals based on your age")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.45))
                        .multilineTextAlignment(.center)
                }

                glassTextField(text: $ageInput, placeholder: "Your age (e.g. 24)", icon: "number", keyboardType: .numberPad)
                    .focused($focused)

                HStack(spacing: 12) {
                    Button {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { step = 0 }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { focused = true }
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.7))
                            .frame(width: 52, height: 52)
                            .background {
                                Circle()
                                    .fill(.ultraThinMaterial)
                                    .overlay(Circle().strokeBorder(Color.white.opacity(0.2), lineWidth: 1))
                            }
                    }
                    .buttonStyle(SpringButtonStyle())

                    Button {
                        let a = Int(ageInput) ?? 0
                        if a < 5 || a > 100 { withAnimation { shake = true }; return }
                        userName = nameInput.trimmingCharacters(in: .whitespaces)
                        userAge  = ageInput
                        onComplete()
                    } label: {
                        ctaLabel(title: "Let's Go!", icon: "sparkles")
                    }
                    .buttonStyle(SpringButtonStyle())
                    .modifier(ShakeEffect(shakes: shake ? 2 : 0))
                    .onChange(of: ageInput) { _, _ in shake = false }
                }
            }
            .padding(28)
        }
        .scaleEffect(appear ? 1 : 0.92)
        .opacity(appear ? 1 : 0)
    }

    // MARK: - Reusable Liquid Card wrapper
    @ViewBuilder
    private func liquidCard<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .background {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .fill(LinearGradient(
                                colors: [Color.white.opacity(0.10), Color.white.opacity(0.02)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .strokeBorder(LinearGradient(
                                colors: [Color.white.opacity(0.45), Color.white.opacity(0.08)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ), lineWidth: 1)
                    )
                    .shadow(color: Color(hex: "#7c6ff7").opacity(0.18), radius: 30, x: 0, y: 12)
                    .shadow(color: .black.opacity(0.30), radius: 12, x: 0, y: 6)
            }
    }

    // MARK: - Liquid Glass Text Field
    private func glassTextField(
        text: Binding<String>,
        placeholder: String,
        icon: String,
        keyboardType: UIKeyboardType = .default
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(Color(hex: "#a78bfa"))
                .frame(width: 24)

            TextField("", text: text, prompt:
                Text(placeholder).foregroundColor(.white.opacity(0.30))
            )
            .font(.system(size: 17, weight: .medium, design: .rounded))
            .foregroundStyle(.white)
            .keyboardType(keyboardType)
            .submitLabel(.continue)
            .autocorrectionDisabled()
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.white.opacity(0.04))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(LinearGradient(
                            colors: [Color(hex: "#7c6ff7").opacity(0.6), Color.white.opacity(0.08)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ), lineWidth: 1)
                )
        }
    }

    // MARK: - CTA Button Label
    private func ctaLabel(title: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Text(title)
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 17)
        .background {
            Capsule()
                .fill(LinearGradient(
                    colors: [Color(hex: "#7c6ff7"), Color(hex: "#a855f7")],
                    startPoint: .leading, endPoint: .trailing
                ))
                .shadow(color: Color(hex: "#7c6ff7").opacity(0.45), radius: 16, x: 0, y: 6)
        }
    }
}

// MARK: - Spring Button Style
struct SpringButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Shake Modifier
struct ShakeEffect: GeometryEffect {
    var shakes: CGFloat = 0
    var animatableData: CGFloat {
        get { shakes }
        set { shakes = newValue }
    }
    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: sin(shakes * .pi * 2) * 8, y: 0))
    }
}