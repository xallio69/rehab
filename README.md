# Recovery Mirror

**"You're not alone"** - An offline-first addiction recovery app with real Reddit recovery stories and optional AI companion.

## Features

- **11,164 Real Recovery Journeys** - Classified Reddit stories with arc types (recovery, relapse, struggling, victory, rock_bottom, support_giver)
- **SOS Emergency Support** - Immediate help when struggling with matched stories
- **AI Companion (Optional)** - ~386MB downloadable Qwen2.5-0.5B model for personalized responses
- **100% Offline** - Works completely without internet after initial setup
- **Craving Tracking** - Log moments and triggers, track patterns
- **Progress Milestones** - 7, 14, 30, 60, 90, 180, 365 day milestones

## Tech Stack

- **Framework**: Flutter 3.24+
- **State**: Provider
- **Storage**: SharedPreferences (local)
- **AI**: Local LLM via llama.cpp (Qwen2.5-0.5B-Instruct-Q4)
- **Platform**: Android & iOS

## Project Structure

```
lib/
├── main.dart                 # App entry, service initialization
├── models/
│   ├── user.dart            # User profile & day count
│   ├── journey.dart         # Reddit journey with entries
│   ├── craving_log.dart     # Craving tracking model
│   └── quote.dart           # Wisdom quotes
├── screens/
│   ├── home_screen.dart     # Day counter, AI greeting, journeys
│   ├── sos_screen.dart      # Emergency support with AI + stories
│   ├── craving_success_screen.dart  # Celebration after resisting
│   ├── journeys_browser_screen.dart # Browse all journeys
│   ├── journey_story_screen.dart    # Read single journey
│   ├── progress_screen.dart         # Stats & milestones
│   ├── settings_screen.dart         # App settings
│   ├── onboarding_screen.dart       # Initial setup
│   ├── log_craving_screen.dart      # Log craving moment
│   └── podcast_screen.dart          # Audio playback (TTS disabled)
├── services/
│   ├── storage_service.dart   # Local persistence
│   ├── journey_service.dart   # Journey loading & matching
│   ├── llm_service.dart       # AI model management
│   ├── llm_prompts.dart       # Optimized prompts for small models
│   └── audio_service.dart     # TTS (currently stubbed)
├── widgets/
│   ├── ai_download_card.dart  # Model download prompt
│   ├── ai_response_card.dart  # AI response display
│   ├── journey_card.dart      # Journey preview card
│   └── ...
├── theme/
│   └── app_theme.dart         # Dark theme colors
└── assets/
    └── data/
        └── sample_journeys.json  # Sample journeys (replace with full dataset)
```

## Setup Instructions

### Prerequisites

- Flutter SDK 3.24+
- Android Studio (for Android) or Xcode 15+ (for iOS)
- ~2GB free disk space

### Quick Start

```bash
# Clone repo
git clone https://github.com/YOUR_USERNAME/addcits.git
cd addcits

# Get dependencies
flutter pub get

# Run on connected device/emulator
flutter run
```

### iOS Setup (Mac Required)

```bash
# After cloning and flutter pub get
cd ios && pod install && cd ..

# Run on simulator
flutter run -d iPhone

# Build for release
flutter build ios --release
```

### Android Setup

```bash
flutter run -d android

# Build release APK
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

## Current Status (January 2025)

### Completed
- [x] Flutter app scaffold with all screens
- [x] Dark theme with recovery-focused colors
- [x] LLM service with download/inference management
- [x] AI prompt templates optimized for 0.5B models
- [x] SOS emergency flow with AI + journey matching
- [x] Craving logging and success celebration
- [x] Home screen with AI greeting
- [x] Journey browser with arc filtering
- [x] Progress screen with milestone tracking
- [x] Onboarding flow
- [x] 11,164 Reddit journeys classified with arcs
- [x] 300+ love quotes extracted

### In Progress
- [ ] Load full journey dataset into app
- [ ] Real LLM integration (currently mock responses)
- [ ] iOS build & test

### Todo
- [ ] TTS with compatible package
- [ ] App Store / Play Store submission
- [ ] Push notifications
- [ ] Weekly reflection feature

## Data Pipeline

Journey data from Reddit processed through:

1. **Extraction** - Reddit API (r/stopdrinking, r/leaves, r/pornfree, etc.)
2. **Classification** - Arc types via LLM (recovery, relapse, struggling, victory, rock_bottom, support_giver)
3. **Export** - JSON for Flutter assets

Data files location: `assets/data/`

## AI Companion

Optional Qwen2.5-0.5B-Instruct (~386MB) running locally:

- **Crisis Response** - Empathetic support when struggling
- **Morning Greeting** - Daily personalized encouragement
- **Craving Survived** - Acknowledgment after resisting
- **Weekly Reflection** - Pattern analysis

All processing on-device. No data leaves the phone.

## Theme Colors

| Color | Hex | Usage |
|-------|-----|-------|
| Background | `#0a0a14` | App background |
| Card | `#151525` | Card surfaces |
| Recovery Green | `#10b981` | Success, progress |
| Relapse Red | `#f43f5e` | SOS, warnings |
| Amber | `#f59e0b` | Caution states |
| Primary Accent | `#8b5cf6` | Purple highlights |
| Me Too Pink | `#ec4899` | Connection |
| Milestone Gold | `#fbbf24` | Achievements |

## Build Notes

### Kotlin Version
Project uses Kotlin 1.9.22 (updated from 1.7.10 for plugin compatibility)

### TTS
flutter_tts removed due to Kotlin compatibility issues. AudioService is stubbed.

### Min SDK
- Android: API 21 (Android 5.0)
- iOS: 12.0

## License

Private - All rights reserved
