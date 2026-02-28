//
//  WellnessState.swift
//  VitalHue — iOS 26 Edition
//

import Foundation
import SwiftUI
import UIKit
import Combine

// MARK: - Wellness State

enum WellnessState: String, Equatable, CaseIterable {
    case resting   = "Resting"
    case active    = "Active"
    case energized = "Energized"
    case elevated  = "Elevated"
    case unknown   = "Unknown"

    var gradientColors: [Color] {
        switch self {
        case .resting:   return [Color(hex: "#0f172a"), Color(hex: "#1e1b4b"), Color(hex: "#0c1445")]
        case .active:    return [Color(hex: "#0c4a6e"), Color(hex: "#065f46"), Color(hex: "#134e5e")]
        case .energized: return [Color(hex: "#78350f"), Color(hex: "#92400e"), Color(hex: "#b45309")]
        case .elevated:  return [Color(hex: "#7f1d1d"), Color(hex: "#991b1b"), Color(hex: "#b91c1c")]
        case .unknown:   return [Color(hex: "#0f172a"), Color(hex: "#1e293b"), Color(hex: "#0f172a")]
        }
    }

    var accentColor: Color {
        switch self {
        case .resting:   return Color(hex: "#818cf8")
        case .active:    return Color(hex: "#34d399")
        case .energized: return Color(hex: "#fbbf24")
        case .elevated:  return Color(hex: "#f87171")
        case .unknown:   return Color(hex: "#94a3b8")
        }
    }

    // Subtle card tint — harmonises with each state
    var cardTint: Color {
        switch self {
        case .resting:   return Color(hex: "#4f46e5").opacity(0.15)
        case .active:    return Color(hex: "#059669").opacity(0.15)
        case .energized: return Color(hex: "#d97706").opacity(0.15)
        case .elevated:  return Color(hex: "#dc2626").opacity(0.15)
        case .unknown:   return Color.white.opacity(0.06)
        }
    }

    var pulseSpeed: Double {
        switch self {
        case .resting:   return 2.2
        case .active:    return 1.5
        case .energized: return 1.0
        case .elevated:  return 0.60
        case .unknown:   return 2.2
        }
    }

    var insight: String {
        switch self {
        case .resting:
            return "Your body is at rest. Perfect time for some pranayama."
        case .active:
            return "Great movement! Your body is in harmony. Keep going."
        case .energized:
            return "Excellent activity! You're crushing your daily goals."
        case .elevated:
            return "Heart rate is high. Try anulom vilom to find your calm."
        case .unknown:
            return "Connecting to your health data…"
        }
    }

    var statusEmoji: String {
        switch self {
        case .resting:   return "🌙"
        case .active:    return "🌿"
        case .energized: return "⚡"
        case .elevated:  return "🔥"
        case .unknown:   return "✨"
        }
    }

    var tag: String {
        switch self {
        case .resting:   return "RESTING"
        case .active:    return "ACTIVE"
        case .energized: return "ENERGIZED"
        case .elevated:  return "HIGH HR"
        case .unknown:   return "SYNCING"
        }
    }
}

// MARK: - Achievement

struct Achievement: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let subtitle: String
    let isUnlocked: Bool
}

// MARK: - ViewModel

class WellnessViewModel: ObservableObject {
    // App state
    @Published var showLanding:    Bool = true
    @Published var showOnboarding: Bool = false
    @Published var userName:       String = ""
    @Published var userAge:        String = ""

    // Health
    @Published var wellnessState:    WellnessState = .unknown
    @Published var isLoading:        Bool = false
    @Published var isAuthorized:     Bool = false

    // Metrics
    @Published var stepsCount:       Double = 0
    @Published var stepsText:        String = "—"
    @Published var stepsProgress:    Double = 0
    @Published var sleepHours:       Double = 0
    @Published var sleepText:        String = "—"
    @Published var sleepProgress:    Double = 0
    @Published var heartRate:        Double = 0
    @Published var heartRateText:    String = "—"
    @Published var heartRateProgress:Double = 0

    // Profile
    @Published var weeklySteps:      [Double] = Array(repeating: 0, count: 7)
    @Published var achievements:     [Achievement] = []

    private let healthKitManager = HealthKitManager()
    private var timer: Timer?
    private var lastState: WellnessState = .unknown

    private let stepGoal:  Double = 10_000
    private let sleepGoal: Double = 7.5

    init() { 
        buildAchievements(steps: 0, sleep: 0, hr: 0)
        // Request HealthKit authorization immediately on app launch
        requestAuthorization()
    }

    // MARK: - Flow control
    func dismissLanding() {
        withAnimation(.spring(response: 0.55, dampingFraction: 0.8)) { showLanding = false }
    }

    func completeOnboarding(name: String, age: String) {
        userName = name
        userAge  = age
        withAnimation(.spring(response: 0.55, dampingFraction: 0.8)) { showOnboarding = false }
        fetchWellnessData()
        startTimer()
    }

    // MARK: - Authorization
    func requestAuthorization() {
        isLoading = true
        healthKitManager.requestAuthorization { [weak self] success, _ in
            DispatchQueue.main.async {
                if success {
                    self?.isAuthorized = true
                    self?.isLoading    = false
                    withAnimation(.spring(response: 0.55, dampingFraction: 0.8)) {
                        self?.showOnboarding = true
                    }
                } else {
                    self?.isLoading = false
                }
            }
        }
    }

    // MARK: - Data fetch
    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            self?.fetchWellnessData()
        }
    }

    func fetchWellnessData() {
        let group = DispatchGroup()
        var hr, steps, sleep: Double?

        group.enter(); healthKitManager.fetchLatestHeartRate  { v in hr    = v; group.leave() }
        group.enter(); healthKitManager.fetchTodaySteps       { v in steps = v; group.leave() }
        group.enter(); healthKitManager.fetchLastNightSleep   { v in sleep = v; group.leave() }

        group.notify(queue: .main) { [weak self] in
            self?.updateAll(hr: hr, steps: steps, sleep: sleep)
        }
    }

    private func updateAll(hr: Double?, steps: Double?, sleep: Double?) {
        let hrVal    = hr    ?? 0
        let stepVal  = steps ?? 0
        let sleepVal = sleep ?? 0

        heartRate         = hrVal
        heartRateText     = hrVal   > 0 ? "\(Int(hrVal)) bpm"   : "—"
        heartRateProgress = hrVal   > 0 ? min(hrVal / 120, 1.0) : 0

        stepsCount    = stepVal
        stepsText     = stepVal > 0 ? "\(Int(stepVal).formatted())" : "—"
        stepsProgress = min(stepVal / stepGoal, 1.0)

        sleepHours    = sleepVal
        sleepText     = sleepVal > 0 ? String(format: "%.1f hrs", sleepVal) : "—"
        sleepProgress = min(sleepVal / sleepGoal, 1.0)

        // State logic — calibrated for Indian norms
        let newState: WellnessState
        if hrVal == 0 {
            newState = .unknown
        } else if hrVal < 65 && stepVal < 2000 {
            newState = .resting
        } else if hrVal >= 100 {
            newState = .elevated
        } else if stepVal >= 8000 || (hrVal >= 75 && hrVal < 100 && stepVal >= 5000) {
            newState = .energized
        } else {
            newState = .active
        }

        if newState != lastState {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            lastState = newState
        }
        wellnessState = newState

        buildAchievements(steps: stepVal, sleep: sleepVal, hr: hrVal)
        generateWeeklySteps(today: stepVal)
        isLoading = false
    }

    private func generateWeeklySteps(today: Double) {
        // Use real data structure - only show today's actual data, others as 0 until collected
        weeklySteps = (0..<7).map { i in
            i == 6 ? today : 0
        }
    }

    private func buildAchievements(steps: Double, sleep: Double, hr: Double) {
        achievements = [
            Achievement(icon: "flame.fill",      title: "10K Warrior",    subtitle: "Walk 10,000 steps",         isUnlocked: steps >= 10000),
            Achievement(icon: "moon.stars.fill",  title: "Deep Sleeper",   subtitle: "Sleep 7+ hours",            isUnlocked: sleep >= 7),
            Achievement(icon: "heart.fill",       title: "Calm Heart",     subtitle: "Resting HR below 70 bpm",   isUnlocked: hr > 0 && hr < 70),
            Achievement(icon: "figure.walk",      title: "Half Way",       subtitle: "5,000 steps done",          isUnlocked: steps >= 5000),
            Achievement(icon: "sun.max.fill",     title: "Morning Mover",  subtitle: "Active steps recorded",     isUnlocked: steps > 800),
            Achievement(icon: "bolt.fill",        title: "Energizer",      subtitle: "Hit 8,000 steps",           isUnlocked: steps >= 8000),
        ]
    }

    deinit { timer?.invalidate() }
}

// MARK: - Color Hex Helper
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:  (a,r,g,b) = (255,(int>>8)*17,(int>>4 & 0xF)*17,(int & 0xF)*17)
        case 6:  (a,r,g,b) = (255,int>>16,int>>8 & 0xFF,int & 0xFF)
        case 8:  (a,r,g,b) = (int>>24,int>>16 & 0xFF,int>>8 & 0xFF,int & 0xFF)
        default: (a,r,g,b) = (255,0,0,0)
        }
        self.init(.sRGB,
                  red:     Double(r)/255,
                  green:   Double(g)/255,
                  blue:    Double(b)/255,
                  opacity: Double(a)/255)
    }
}
