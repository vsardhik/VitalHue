import SwiftUI

struct MainWellnessView: View {
    let wellnessState: WellnessState
    let isLoading: Bool
    let isAuthorized: Bool
    let stepsText: String
    let stepsProgress: Double
    let sleepText: String
    let onRequestAuth: () -> Void
    
    @State private var pulsing = false
    @State private var gradientShift = false
    
    var body: some View {
        ZStack {
            
            // MARK: - Background
            LinearGradient(
                colors: wellnessState.gradientColors,
                startPoint: gradientShift ? .topLeading : .bottomTrailing,
                endPoint: gradientShift ? .bottomTrailing : .topLeading
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 6).repeatForever(autoreverses: true), value: gradientShift)
            .onAppear { gradientShift.toggle() }
            
            VStack(spacing: 32) {
                
                Spacer(minLength: 40)
                
                // MARK: - State Title
                Text(wellnessState.rawValue.uppercased())
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .tracking(2)
                    .animation(.easeInOut, value: wellnessState)
                
                // MARK: - Hero Pulse
                ZStack {
                    Circle()
                        .fill(.white.opacity(0.15))
                        .frame(width: 220, height: 220)
                        .blur(radius: 30)
                        .scaleEffect(pulsing ? 1.1 : 0.9)
                    
                    Circle()
                        .fill(.white.opacity(0.25))
                        .frame(width: 150, height: 150)
                        .scaleEffect(pulsing ? 1.05 : 0.95)
                    
                    Circle()
                        .fill(Color.white)
                        .frame(width: 70, height: 70)
                        .shadow(color: .white.opacity(0.6), radius: 20)
                        .scaleEffect(pulsing ? 1.08 : 0.92)
                }
                .onAppear {
                    withAnimation(.easeInOut(duration: wellnessState.pulseSpeed)
                        .repeatForever(autoreverses: true)) {
                        pulsing = true
                    }
                }
                
                // MARK: - Stats Cards
                HStack(spacing: 20) {
                    statCard(
                        icon: "figure.walk",
                        title: "STEPS",
                        value: stepsText,
                        progress: stepsProgress
                    )
                    
                    statCard(
                        icon: "moon.fill",
                        title: "SLEEP",
                        value: sleepText,
                        progress: nil
                    )
                }
                .padding(.horizontal, 20)
                
                // MARK: - Insight
                VStack(spacing: 8) {
                    Text("INSIGHT")
                        .font(.caption)
                        .tracking(3)
                        .foregroundColor(.white.opacity(0.6))
                    
                    Text(wellnessState.insight)
                        .font(.title3)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
                }
                
                Spacer()
            }
            
            overlayViews
        }
    }
}

private extension MainWellnessView {
    
    var overlayViews: some View {
        Group {
            if isLoading {
                loadingOverlay
            } else if !isAuthorized {
                authorizationOverlay
            }
        }
    }
    
    var loadingOverlay: some View {
        VStack(spacing: 20) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                .scaleEffect(1.5)
            
            Text("Loading health data...")
                .font(.headline)
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.opacity(0.3))
    }
    
    var authorizationOverlay: some View {
        VStack(spacing: 24) {
            VStack(spacing: 12) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 48))
                    .foregroundColor(.white)
                
                Text("Health Access Required")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                Text("We need access to your health data to provide personalized wellness insights.")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            }
            
            Button(action: onRequestAuth) {
                HStack {
                    Text("Grant Access")
                        .font(.headline)
                        .fontWeight(.medium)
                    
                    Image(systemName: "arrow.right")
                        .font(.headline)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 32)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 25)
                        .fill(Color.white.opacity(0.2))
                        .overlay(
                            RoundedRectangle(cornerRadius: 25)
                                .stroke(Color.white.opacity(0.3), lineWidth: 1)
                        )
                )
            }
            .buttonStyle(PlainButtonStyle())
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.opacity(0.4))
    }
    
    func statCard(icon: String,
                  title: String,
                  value: String,
                  progress: Double?) -> some View {
        
        VStack(spacing: 14) {
            
            ZStack {
                if let progress = progress {
                    ProgressRing(progress: progress)
                        .frame(width: 65, height: 65)
                }
                
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(.white)
            }
            
            Text(value)
                .font(.headline)
                .foregroundColor(.white)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 150)
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 28)
                        .stroke(Color.white.opacity(0.2))
                )
        )
        .shadow(color: .black.opacity(0.2), radius: 15, y: 10)
    }
}
