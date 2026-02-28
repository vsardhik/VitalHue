//
//  ProfileView.swift
//  VitalHue — iOS 26 Edition
//

import SwiftUI
import Combine

struct ProfileView: View {
    @ObservedObject var vm: WellnessViewModel
    @State private var appear      = false
    @State private var chartAnim   = false
    @State private var selectedDay: Int? = nil
    @State private var editSheet   = false

    private let days = ["Mon","Tue","Wed","Thu","Fri","Sat","Sun"]

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Dark background
                LinearGradient(
                    colors: [Color(hex: "#07080f"), Color(hex: "#0d1520")],
                    startPoint: .top, endPoint: .bottom
                ).ignoresSafeArea()

                // Soft accent orb
                Circle()
                    .fill(Color(hex: "#4f46e5").opacity(0.10))
                    .frame(width: 350).blur(radius: 80)
                    .offset(x: 60, y: -120)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 22) {
                        // Dynamic Island / notch clearance
                        Spacer().frame(height: geo.safeAreaInsets.top + 20)
                        
                        topBar
                        profileHero
                        summaryRow
                        weeklyChart
                        achievementsSection
                        tipsCarousel
                        
                        // Tab bar clearance
                        Spacer().frame(height: geo.safeAreaInsets.bottom + 96)
                    }
                }
            }
        }
        .ignoresSafeArea(edges: .top)
        .onAppear {
            withAnimation(.spring(response: 0.65, dampingFraction: 0.75).delay(0.1)) { appear = true }
            withAnimation(.easeOut(duration: 1.0).delay(0.45)) { chartAnim = true }
        }
        .sheet(isPresented: $editSheet) { editProfileSheet }
    }

    // MARK: - Top Bar
    private var topBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Profile")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            
            Spacer()
            
            // Profile icon button
            Button { editSheet = true } label: {
                ZStack {
                    Circle()
                        .fill(Color(hex: "#fb923c").opacity(0.15))
                        .frame(width: 40, height: 40)
                    Image(systemName: "square.and.pencil.circle.fill")
                        .font(.system(size: 24, weight: .medium))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(Color(hex: "#fb923c"))
                }
            }
            .buttonStyle(SpringButtonStyle())
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Profile Hero
    private var profileHero: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [Color(hex: "#6366f1"), Color(hex: "#a855f7"), Color(hex: "#ec4899")],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ))
                    .frame(width: 86, height: 86)
                    .shadow(color: Color(hex: "#6366f1").opacity(0.45), radius: 22)

                Image(systemName: "person.fill")
                    .font(.system(size: 38))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(.white)
            }
            .scaleEffect(appear ? 1 : 0.55)
            .animation(.spring(response: 0.6, dampingFraction: 0.65).delay(0.1), value: appear)

            VStack(spacing: 4) {
                Text(vm.userName.isEmpty ? "Health Profile" : vm.userName)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                if !vm.userAge.isEmpty {
                    Text("Age \(vm.userAge)")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.42))
                }
                HStack(spacing: 5) {
                    Circle().fill(vm.wellnessState.accentColor).frame(width: 6, height: 6)
                    Text("Currently \(vm.wellnessState.rawValue)")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(vm.wellnessState.accentColor)
                }
            }
            .opacity(appear ? 1 : 0)
            .offset(y: appear ? 0 : 10)
            .animation(.easeOut(duration: 0.5).delay(0.22), value: appear)
        }
    }

    // MARK: - Summary Row
    private var summaryRow: some View {
        HStack(spacing: 12) {
            summaryPill(emoji: "👣",  value: vm.stepsText == "—"    ? "—"     : vm.stepsText,
                        label: "STEPS",  color: Color(hex: "#22d3ee"))
            summaryPill(emoji: "😴",  value: vm.sleepText == "—"    ? "—"     : vm.sleepText,
                        label: "SLEEP",  color: Color(hex: "#818cf8"))
            summaryPill(emoji: "❤️",  value: vm.heartRateText == "—" ? "—" : vm.heartRateText,
                        label: "HEART",  color: Color(hex: "#f472b6"))
        }
        .padding(.horizontal, 20)
        .opacity(appear ? 1 : 0)
        .offset(y: appear ? 0 : 18)
        .animation(.spring(response: 0.65, dampingFraction: 0.74).delay(0.2), value: appear)
    }

    private func summaryPill(emoji: String, value: String, label: String, color: Color) -> some View {
        VStack(spacing: 10) {
            Text(emoji).font(.system(size: 26))
            Text(value)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1).minimumScaleFactor(0.6)
            Text(label)
                .font(.system(size: 9, weight: .bold, design: .rounded))
                .foregroundStyle(color)
                .tracking(1.5)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(color.opacity(0.22), lineWidth: 1)
                )
        }
    }

    // MARK: - Weekly Chart
    private var weeklyChart: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Weekly Steps")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("Last 7 days")
                        .font(.system(size: 12)).foregroundStyle(.white.opacity(0.38))
                }
                Spacer()
                HStack(spacing: 5) {
                    Image(systemName: "target")
                        .font(.system(size: 11, weight: .semibold))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(Color(hex: "#22d3ee"))
                    Text("10K Goal")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color(hex: "#22d3ee"))
                }
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background {
                    Capsule()
                        .fill(Color(hex: "#22d3ee").opacity(0.10))
                        .overlay(Capsule().strokeBorder(Color(hex: "#22d3ee").opacity(0.25), lineWidth: 1))
                }
            }

            HStack(alignment: .bottom, spacing: 7) {
                ForEach(0..<7, id: \.self) { i in
                    let steps  = vm.weeklySteps.count > i ? vm.weeklySteps[i] : 0
                    let height = chartAnim ? max(CGFloat(steps / 10_000) * 140, 10) : 10
                    let isGoal = steps >= 10_000
                    let isToday = i == 6

                    VStack(spacing: 5) {
                        if isGoal {
                            Image(systemName: "star.fill")
                                .font(.system(size: 7))
                                .foregroundStyle(Color(hex: "#fbbf24"))
                        } else {
                            Spacer().frame(height: 11)
                        }
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(isGoal
                                  ? LinearGradient(colors: [Color(hex: "#fbbf24"), Color(hex: "#f59e0b")], startPoint: .top, endPoint: .bottom)
                                  : LinearGradient(colors: [Color(hex: "#22d3ee").opacity(0.75), Color(hex: "#22d3ee").opacity(0.25)], startPoint: .top, endPoint: .bottom)
                            )
                            .frame(height: height)
                            .overlay(
                                isToday
                                ? RoundedRectangle(cornerRadius: 6).strokeBorder(Color.white.opacity(0.45), lineWidth: 1.5)
                                : nil
                            )
                            .animation(.spring(response: 0.8, dampingFraction: 0.7).delay(Double(i) * 0.06), value: chartAnim)
                            .onTapGesture { withAnimation { selectedDay = selectedDay == i ? nil : i } }

                        Text(days[i])
                            .font(.system(size: 9, weight: isToday ? .bold : .regular, design: .rounded))
                            .foregroundStyle(isToday ? .white : .white.opacity(0.40))
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 165)

            if let sel = selectedDay, sel < vm.weeklySteps.count {
                HStack(spacing: 4) {
                    Image(systemName: "calendar").font(.system(size: 11)).foregroundStyle(.white.opacity(0.40))
                    Text("\(days[sel]): ")
                        .font(.system(size: 12, weight: .semibold, design: .rounded)).foregroundStyle(.white.opacity(0.55))
                    Text("\(Int(vm.weeklySteps[sel]).formatted()) steps")
                        .font(.system(size: 12, weight: .bold, design: .rounded)).foregroundStyle(.white)
                    Spacer()
                }
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }

            HStack(spacing: 6) {
                Image(systemName: "star.fill").font(.system(size: 8)).foregroundStyle(Color(hex: "#fbbf24"))
                Text("Stars mark days where 10,000+ steps were hit")
                    .font(.system(size: 10)).foregroundStyle(.white.opacity(0.35))
            }
        }
        .padding(20)
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                )
        }
        .padding(.horizontal, 20)
        .opacity(appear ? 1 : 0)
        .offset(y: appear ? 0 : 22)
        .animation(.spring(response: 0.68, dampingFraction: 0.74).delay(0.28), value: appear)
    }

    // MARK: - Achievements
    private var achievementsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "trophy.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(Color(hex: "#fbbf24"))
                Text("Achievements")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Spacer()
                Text("\(vm.achievements.filter(\.isUnlocked).count)/\(vm.achievements.count)")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(hex: "#818cf8"))
            }
            .padding(.horizontal, 22)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 14) {
                ForEach(Array(vm.achievements.enumerated()), id: \.element.id) { idx, a in
                    achieveBadge(a, delay: Double(idx) * 0.07)
                }
            }
            .padding(.horizontal, 20)
        }
        .opacity(appear ? 1 : 0)
        .offset(y: appear ? 0 : 18)
        .animation(.spring(response: 0.68, dampingFraction: 0.74).delay(0.38), value: appear)
    }

    private func achieveBadge(_ a: Achievement, delay: Double) -> some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(a.isUnlocked
                          ? LinearGradient(colors: [Color(hex: "#6366f1"), Color(hex: "#a855f7")], startPoint: .topLeading, endPoint: .bottomTrailing)
                          : LinearGradient(colors: [Color.white.opacity(0.06), Color.white.opacity(0.03)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(width: 58, height: 58)
                    .shadow(color: a.isUnlocked ? Color(hex: "#6366f1").opacity(0.45) : .clear, radius: 12)

                Image(systemName: a.icon)
                    .font(.system(size: 23, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(a.isUnlocked ? .white : .white.opacity(0.18))
            }
            Text(a.title)
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundStyle(a.isUnlocked ? .white : .white.opacity(0.25))
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .scaleEffect(appear ? 1 : 0.65)
        .opacity(appear ? 1 : 0)
        .animation(.spring(response: 0.55, dampingFraction: 0.65).delay(0.38 + delay), value: appear)
    }

    // MARK: - Tips Carousel
    private var tipsCarousel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(Color(hex: "#fbbf24"))
                Text("WELLNESS TIPS")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.40))
                    .tracking(2)
            }
            .padding(.horizontal, 22)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    tipCard(emoji:"🧘", title:"Pranayama",      tip:"10 mins daily breathing reduces stress & balances heart rate",         color: Color(hex:"#818cf8"))
                    tipCard(emoji:"🥗", title:"Balanced Thali", tip:"A complete thali gives you all essential macro & micro nutrients",     color: Color(hex:"#4ade80"))
                    tipCard(emoji:"🚶", title:"Morning Walk",   tip:"30 mins in the morning sets your step count & metabolism for the day", color: Color(hex:"#22d3ee"))
                    tipCard(emoji:"💤", title:"Sleep Cycle",    tip:"Aim for 7–8 hrs. Sleeping 10PM–6AM gives the best quality rest",      color: Color(hex:"#f472b6"))
                    tipCard(emoji:"💧", title:"Hydration",      tip:"Drink 8–10 glasses daily. Crucial in Indian summers for recovery",     color: Color(hex:"#fb923c"))
                }
                .padding(.horizontal, 20)
            }
        }
        .opacity(appear ? 1 : 0)
        .offset(y: appear ? 0 : 18)
        .animation(.spring(response: 0.68, dampingFraction: 0.74).delay(0.48), value: appear)
    }

    private func tipCard(emoji: String, title: String, tip: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(emoji).font(.system(size: 28))
            Text(title)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text(tip)
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.55))
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(width: 185)
        .padding(18)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(color.opacity(0.22), lineWidth: 1)
                )
        }
    }

    // MARK: - Edit Sheet
    private var editProfileSheet: some View {
        NavigationStack {
            ZStack {
                Color(hex: "#07080f").ignoresSafeArea()
                LinearGradient(
                    colors: [Color(hex: "#0d1b4b").opacity(0.6), Color(hex: "#1a0533").opacity(0.4)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ).ignoresSafeArea()

                VStack(spacing: 28) {
                    Spacer()
                    VStack(spacing: 20) {
                        Text("Edit Profile")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)

                        editField(title: "Name", binding: $vm.userName,
                                  icon: "person.fill", placeholder: "Your name")
                        editField(title: "Age",  binding: $vm.userAge,
                                  icon: "calendar", placeholder: "Your age",
                                  keyboardType: .numberPad)
                    }
                    Spacer()
                }
                .padding(.horizontal, 28)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { editSheet = false }
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.60))
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") { editSheet = false }
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(Color(hex: "#a78bfa"))
                }
            }
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
            .preferredColorScheme(.dark)
        }
    }

    private func editField(title: String, binding: Binding<String>,
                            icon: String, placeholder: String,
                            keyboardType: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.45))
                .tracking(1.5)
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .medium))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(Color(hex: "#a78bfa"))
                    .frame(width: 22)
                TextField("", text: binding, prompt:
                    Text(placeholder).foregroundColor(.white.opacity(0.28))
                )
                .font(.system(size: 17, weight: .medium, design: .rounded))
                .foregroundStyle(.white)
                .keyboardType(keyboardType)
                .autocorrectionDisabled()
            }
            .padding(.horizontal, 18).padding(.vertical, 16)
            .background {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(Color(hex: "#7c6ff7").opacity(0.40), lineWidth: 1)
                    )
            }
        }
    }
}
