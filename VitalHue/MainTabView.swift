//
//  MainTabView.swift
//  VitalHue
//
//  Created by GEU on 28/02/26.
//


//
//  MainTabView.swift
//  VitalHue — iOS 26 Liquid Glass Tab Bar
//

import SwiftUI
import Combine

struct MainTabView: View {
    @EnvironmentObject var vm: WellnessViewModel
    @State private var selectedTab: Int = 0
    @State private var tabAppear = false

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                if selectedTab == 0 {
                    HomeView(vm: vm)
                        .transition(.opacity)
                } else {
                    ProfileView(vm: vm)
                        .transition(.opacity)
                }
            }
            .ignoresSafeArea()

            liquidGlassTabBar
                .offset(y: tabAppear ? 0 : 120)
                .animation(.spring(response: 0.55, dampingFraction: 0.78).delay(0.4), value: tabAppear)
        }
        .ignoresSafeArea(edges: .bottom)
        .onAppear { tabAppear = true }
        .animation(.easeInOut(duration: 0.25), value: selectedTab)
    }

    // MARK: - Liquid Glass Tab Bar
    private var liquidGlassTabBar: some View {
        HStack(spacing: 0) {
            tabButton(symbol: selectedTab == 0 ? "house.fill" : "house",
                      label: "Home", index: 0)
            tabButton(symbol: selectedTab == 1 ? "person.fill" : "person",
                      label: "Profile", index: 1)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
        .background {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(
                    Capsule()
                        .fill(LinearGradient(
                            colors: [Color.white.opacity(0.18), Color.white.opacity(0.04)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ))
                )
                .overlay(
                    Capsule()
                        .strokeBorder(LinearGradient(
                            colors: [Color.white.opacity(0.55), Color.white.opacity(0.10)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.22), radius: 24, x: 0, y: 10)
                .shadow(color: .black.opacity(0.10), radius: 4,  x: 0, y: 2)
        }
        .padding(.horizontal, 48)
        .padding(.bottom, 28)
    }

    private func tabButton(symbol: String, label: String, index: Int) -> some View {
        let active = selectedTab == index
        return Button {
            guard selectedTab != index else { return }
            withAnimation(.spring(response: 0.38, dampingFraction: 0.72)) { selectedTab = index }
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        } label: {
            Image(systemName: symbol)
                .font(.system(size: active ? 17 : 19, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(active ? .white : .white.opacity(0.40))
                .padding(.horizontal, 18)
                .padding(.vertical, 13)
                .background {
                    if active {
                        Capsule()
                            .fill(LinearGradient(
                                colors: [Color(hex: "#7c6ff7"), Color(hex: "#a855f7")],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ))
                            .shadow(color: Color(hex: "#7c6ff7").opacity(0.5), radius: 14, x: 0, y: 4)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.38, dampingFraction: 0.72), value: active)
    }
}
