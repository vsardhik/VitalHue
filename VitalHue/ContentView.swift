//
//  ContentView.swift
//  VitalHue 

import SwiftUI
import Combine

struct ContentView: View {
    @StateObject private var vm = WellnessViewModel()

    var body: some View {
        ZStack {
            // ── 1. Landing ────────────────────────────────────────────
            if vm.showLanding {
                LandingView {
                    vm.dismissLanding()
                    vm.requestAuthorization()
                }
                .transition(.asymmetric(
                    insertion: .opacity,
                    removal:   .scale(scale: 1.04).combined(with: .opacity)
                ))
                .zIndex(3)
            }

            // ── 2. Onboarding (name + age) ────────────────────────────
            if vm.showOnboarding {
                OnboardingView(
                    userName: $vm.userName,
                    userAge:  $vm.userAge
                ) {
                    vm.completeOnboarding(name: vm.userName, age: vm.userAge)
                }
                .transition(.asymmetric(
                    insertion: .scale(scale: 0.94).combined(with: .opacity),
                    removal:   .scale(scale: 1.04).combined(with: .opacity)
                ))
                .zIndex(2)
            }

            // ── 3. Main App ───────────────────────────────────────────
            if !vm.showLanding && !vm.showOnboarding {
                MainTabView()
                    .environmentObject(vm)
                    .transition(.asymmetric(
                        insertion: .scale(scale: 0.96).combined(with: .opacity),
                        removal:   .opacity
                    ))
                    .zIndex(1)
            }
        }
        .animation(.spring(response: 0.55, dampingFraction: 0.80), value: vm.showLanding)
        .animation(.spring(response: 0.55, dampingFraction: 0.80), value: vm.showOnboarding)
    }
}

#Preview { ContentView() }
