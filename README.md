# KOOKA! Learning Hub 🎓

A cross-platform Flutter educational app designed to make learning engaging and interactive for students while providing teachers with powerful analytics.

## Features

### For Students
- **Adaptive Quizzes** — Interactive quizzes that adjust difficulty based on performance
- **Story World** — Immersive story-based learning experiences
- **Creative Challenges** — Fun, creative exercises to reinforce concepts
- **Audio & TTS Support** — Background audio and text-to-speech for accessibility

### For Teachers
- **Quiz Setup** — Create and configure quizzes tailored to your curriculum
- **Analytics Dashboard** — Track student performance, identify trends, and measure progress
- **Role Management** — Switch between student and teacher views

## Tech Stack

- **Framework:** Flutter (Dart)
- **State Management:** Provider
- **UI:** Material Design with Google Fonts
- **Audio:** audioplayers + flutter_tts (text-to-speech)
- **Testing:** flutter_test

## Getting Started

### Prerequisites
- Flutter SDK ^3.12.1
- Dart SDK (bundled with Flutter)

### Installation

```bash
# Clone the repository
git clone https://github.com/hanennkam/kooka-app.git
cd kooka-app

# Install dependencies
flutter pub get

# Run the app
flutter run
```

## Project Structure

```
lib/
├── main.dart                 # App entry point & routing
├── models/
│   └── quiz_question.dart    # Quiz question data models
├── screens/
│   ├── splash_screen.dart
│   ├── role_select_screen.dart
│   ├── quiz_entry_screen.dart
│   ├── adaptive_quiz_screen.dart
│   ├── teacher_quiz_setup_screen.dart
│   ├── story_world_screen.dart
│   ├── creative_challenges_screen.dart
│   └── analytics_dashboard_screen.dart
├── services/
│   ├── audio_service.dart
│   ├── tts_service.dart
│   └── firebase_service.dart
└── theme/
    └── app_theme.dart
```

## License

Private project — all rights reserved.
