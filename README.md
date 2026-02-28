# VitalHue 🫀

> **Swift Student Challenge 2026 Submission**
> A beautiful, colour-driven wellness app for iOS 26 that turns your health data into a living, breathing visual experience.

---

## What is VitalHue?

VitalHue reads your heart rate, step count, and sleep data from Apple Health and reflects your body's state through colour, animation, and gentle insight — no complex charts, no medical jargon. Just a calm, honest picture of how you're doing right now.

The app was designed with Indian health norms in mind — 10,000 step goals, sleep schedules, and wellness states tuned for everyday Indian lifestyles.

---

## Screenshots

| Landing | Onboarding | Home — Active | Home — Energized | Profile |
|--------|-----------|---------------|-----------------|---------|
| Deep indigo welcome screen | Name + age setup | Teal pulse, step stats | Amber glow, 10K steps 🎉 | Weekly chart + achievements |

---

## Features

- 🌈 **5 Wellness States** — Resting, Active, Energized, Elevated, Unknown — each with a unique gradient, pulse speed, and insight
- 💓 **Live Heart Rate** — Real-time BPM from Apple Health with animated pulse rings
- 👣 **Step Tracking** — Daily progress arc, weekly bar chart, 10K celebration burst
- 😴 **Sleep Insights** — Last night's sleep hours with progress toward your 7.5 hr goal
- ✨ **Onboarding** — Name and age input with liquid glass cards after Health access is granted
- 🏆 **Achievements** — 6 unlockable badges (10K Warrior, Deep Sleeper, Calm Heart, and more)
- 💡 **Indian Wellness Tips** — Pranayama, balanced thali, morning walk, hydration — in a scrollable carousel
- 🪟 **iOS 26 Liquid Glass UI** — `ultraThinMaterial` cards, gradient stroke borders, floating capsule tab bar
- 📱 **SF Symbols throughout** — `house.fill`, `person.fill`, `heart.fill`, `sparkles` — no custom icons needed

---

## Tech Stack

| Technology | Purpose |
|-----------|---------|
| **SwiftUI** | All UI — animations, layouts, transitions |
| **HealthKit** | Heart rate, step count, sleep analysis |
| **UIKit** (minimal) | Haptic feedback only (`UIImpactFeedbackGenerator`) |
| **No third-party libraries** | Pure Apple frameworks |
| **No backend / no accounts** | All data stays on device |

---

## Requirements

- **iOS 26.3** or later
- **iPhone** (optimised for Dynamic Island devices — iPhone 15 Pro, 16 Pro, 17 Pro)
- **Xcode 26** or later
- **Apple Health** permission required at runtime

---

## Project Structure

```
VitalHue/
├── VitalHueApp.swift          # @main entry point
├── ContentView.swift          # Root view — manages Landing → Onboarding → App flow
├── WellnessState.swift        # WellnessState enum + WellnessViewModel + Color hex helper
├── HealthKitManager.swift     # All HealthKit queries (heart rate, steps, sleep)
├── LandingView.swift          # Cinematic onboarding/welcome screen
├── OnboardingView.swift       # Name + age input (post Health access)
├── HomeView.swift             # Main dashboard — pulse hero, stats grid, insight card
├── ProfileView.swift          # Weekly chart, achievements, tips, edit profile sheet
└── MainTabView.swift          # iOS 26 liquid glass floating tab bar
```

---

## App Flow

```
App Launch
    └── LandingView
            └── Tap "Connect Health Data"
                    └── Apple Health Permission Dialog
                            ├── Granted → OnboardingView (name + age)
                            │               └── MainTabView
                            │                       ├── HomeView  (tab 1)
                            │                       └── ProfileView (tab 2)
                            └── Denied → stays on LandingView (can retry)
```

---

## How to Run

1. Clone this repo
2. Open `VitalHue.xcodeproj` in Xcode 26
3. Select your iPhone target or a simulator running iOS 26
4. Make sure `NSHealthShareUsageDescription` is in `Info.plist` (see below)
5. Press **Run** (`⌘ R`)

### Required Info.plist entry

```xml
<key>NSHealthShareUsageDescription</key>
<string>VitalHue reads your heart rate, steps, and sleep to show your wellness state.</string>
```

> ⚠️ HealthKit does **not** work on the iOS Simulator for real data. Use a physical iPhone for live heart rate and step readings. The simulator will show "Syncing…" until real data is available.

---

## Wellness States

| State | Condition | Gradient | Pulse Speed |
|-------|-----------|----------|-------------|
| 🌙 Resting | HR < 65 and steps < 2,000 | Deep navy → indigo | 2.2s (slow) |
| 🌿 Active | HR normal, steps 2K–7K | Teal → forest green | 1.5s |
| ⚡ Energized | Steps ≥ 8,000 or HR 75–99 + steps ≥ 5K | Amber → gold | 1.0s |
| 🔥 Elevated | HR ≥ 100 | Deep red → crimson | 0.6s (fast) |
| ✨ Unknown | No data yet | Dark slate | 2.2s |

---

## Accessibility

- All SF Symbols support VoiceOver automatically
- Text uses `.rounded` design for readability
- Information is never conveyed by colour alone — every card has a label + number
- Tap targets meet Apple's minimum 44×44pt guideline
- Haptic feedback on every state change and tab switch
- `.preferredColorScheme(.dark)` set app-wide for consistent contrast

---

## License

This project was created for the **Apple Swift Student Challenge 2026**.
Feel free to explore the code for learning purposes.

---

## Author

Made with ❤️ in India.
Built for the Swift Student Challenge 2026 using SwiftUI + HealthKit + iOS 26 Liquid Glass.
