# 🎬 Video Player App

[![GitHub](https://img.shields.io/badge/GitHub-Repo-blue?logo=github)](https://github.com/Padmalochansahuu/Video_Player)

Cross-platform Flutter app with looping background video and animated text overlay.

---## Features (short)

- Auto-play looping background video (local asset)

## ✨ Features- Centered text overlay with semi-transparent background

- Responsive: adapts to portrait & landscape across mobile, tablet, desktop, TV

- ✅ **Auto-play looping video** - Background video plays automatically and loops- Tap-to-show play/pause control (auto-hide after 3s)

- ✅ **Animated text overlay** - "Welcome to Infinitesimul" fades in (0.8s) → stays (2s) → fades out (0.8s)- Smooth welcome fade-in/out animation on app start

- ✅ **Tap-to-control** - Tap screen to show/hide play/pause button (auto-hides after 3s)- Works on Android, iOS, macOS, Windows, Linux, Web, Android TV

- ✅ **Responsive design** - Adapts text size for phones, tablets, TVs, desktop

- ✅ **Orientation support** - Works in portrait and landscape## Quick setup (short)

- ✅ **7 platforms** - Android, iOS, macOS, Windows, Linux, Web, Android TV1. Install Flutter: https://flutter.dev/docs/get-started/install

2. Fetch deps:

---```bash

flutter pub get

## 🎯 Design Overview```

3. Run:

``````bash

┌─────────────────────────────────────────┐# Android / iOS / desktop (auto-detect device)

│           App Launch                    │flutter run

└────────────────┬────────────────────────┘

                 │# Web (Chrome)

                 ▼flutter run -d chrome

┌─────────────────────────────────────────┐```

│   Video Player (auto-play, looping)     │

│   ├─ Asset: sample_video.mp4            │Notes:

│   ├─ Wakelock enabled                   │- The app uses `assets/videos/sample_video.mp4`. Replace or keep the provided file.

│   └─ Orientation: all supported         │- On web the video may start muted due to browser autoplay policies; tap the screen once to enable audio.

└────────────────┬────────────────────────┘
                 │
        ┌────────┴────────┐
        ▼                 ▼
┌──────────────┐   ┌──────────────┐
│ Text Overlay │   │ Play/Pause   │
│ (fade anim)  │   │ (tap control)│
└──────────────┘   └──────────────┘
```

---

## 🚀 Quick Setup

### Prerequisites
- **Flutter SDK**: `3.35.6` (stable) → [Install Flutter](https://flutter.dev/docs/get-started/install)
- **Dart SDK**: `3.9.2` (included with Flutter)

### Installation

1. **Clone the repo**
```bash
git clone https://github.com/Padmalochansahuu/Video_Player.git
cd Video_Player
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Add video file** (if needed)
   - Place your MP4 video at `assets/videos/sample_video.mp4`
   - Or keep the existing video file

---

## 📱 Run on Different Platforms

### Android
```bash
# Connect device or start emulator
flutter run
```

### iOS
```bash
# Open simulator or connect device
flutter run -d ios
```

### Web (Chrome)
```bash
flutter run -d chrome
```
**Note**: Video starts muted on web (browser policy). Tap screen once to enable audio.

### macOS
```bash
flutter run -d macos
```

### Windows
```bash
flutter run -d windows
```

### Linux
```bash
flutter run -d linux
```

### Android TV
```bash
# Enable ADB on TV, find TV IP
adb connect <TV-IP>:5555
flutter run
```

---

## 🛠️ Technical Stack

| Component | Version/Package |
|-----------|----------------|
| **Framework** | Flutter 3.35.6 (stable) |
| **Language** | Dart 3.9.2 |
| **Video Player** | `video_player: ^2.8.2` |
| **Wakelock** | `wakelock_plus: ^1.2.1` |
| **Platform Support** | Android, iOS, Web, Desktop (Win/Mac/Linux), TV |

---

## 📦 Dependencies

```yaml
dependencies:
  flutter: sdk
  video_player: ^2.8.2      # Cross-platform video playback
  wakelock_plus: ^1.2.1     # Prevent screen sleep
  cupertino_icons: ^1.0.8   # iOS icons
```

---

## 🎨 Implementation Approach

### 1. **Video Playback**
- Uses `VideoPlayerController.asset()` for local video
- Auto-play with `controller.play()`
- Looping enabled with `controller.setLooping(true)`
- Wakelock prevents screen sleep during playback

### 2. **Text Overlay Animation**
- `AnimationController` with 800ms duration
- `FadeTransition` widget for smooth opacity changes
- Timeline: fade-in → stay 2s → fade-out → hide
- Uses `Curves.easeInOut` for natural motion

### 3. **Play/Pause Control**
- `GestureDetector` wraps entire video stack
- Tap shows circular button with play/pause icon
- `Timer` auto-hides button after 3 seconds
- Updates icon based on `controller.value.isPlaying`

### 4. **Responsive Design**
- `MediaQuery` detects screen size and orientation
- Font size calculation:
  - Portrait: 24px (phone) → 64px (TV)
  - Landscape: 20px (phone) → 48px (TV)
- Video maintains aspect ratio with `AspectRatio` widget

### 5. **Platform Handling**
- Web: Video starts muted (autoplay policy), unmutes on tap
- Native: Full audio from start
- All platforms: Portrait + landscape orientations

---

## 📂 Project Structure

```
task/
├── lib/
│   ├── main.dart                    # Main app (video player + overlay)
│   └── utils/
│       ├── web_permissions_stub.dart # Stub for non-web platforms
│       └── web_permissions_web.dart  # Web audio permissions
├── assets/
│   └── videos/
│       └── sample_video.mp4         # Video file (user-provided)
├── android/                         # Android config
├── ios/                             # iOS config
├── web/                             # Web config
├── macos/                           # macOS config
├── windows/                         # Windows config
├── linux/                           # Linux config
└── pubspec.yaml                     # Dependencies
```

---

## 🎯 Key Features Explained

### Welcome Text Animation
- **Fade In**: 800ms smooth entrance
- **Display**: 2 seconds readable
- **Fade Out**: 800ms smooth exit
- **Total**: ~4 seconds, shows once on launch

### Play/Pause Button
- **Trigger**: Tap anywhere on screen
- **Display**: 3 seconds auto-hide
- **Design**: Circular, semi-transparent, centered
- **Icon**: ▶ (play) or ⏸ (pause)

### Orientation Support
- **All modes**: Portrait up/down, Landscape left/right
- **Text resize**: Automatically adjusts for orientation
- **Video fit**: Maintains aspect ratio in all orientations

---
## ⚡ Performance Notes

- **Video Size**: Keep under 50MB for optimal performance
- **Format**: MP4 (H.264 codec) recommended
- **Resolution**: 1920x1080 or lower for mobile
- **FPS**: 60 FPS smooth animations
- **Memory**: Efficient video caching by platform

---

## 🐛 Troubleshooting

| Issue | Solution |
|-------|----------|
| Video not playing | Check `assets/videos/sample_video.mp4` exists |
| Web video muted | Tap screen once to enable audio (browser policy) |
| Build errors | Run `flutter clean && flutter pub get` |
| Orientation locked | Check device settings allow rotation |

---

## 📝 Version Info

- **Flutter Version**: 3.35.6 (stable channel)
- **Dart Version**: 3.9.2
- **Minimum Android**: API 21 (Android 5.0)
- **Minimum iOS**: 12.0
- **Minimum macOS**: 10.14

---

## 👨‍💻 Development

**Hot Reload**: Save files to see changes instantly
```bash
flutter run
# Press 'r' for hot reload
# Press 'R' for hot restart
```

**Debug**: Check logs
```bash
flutter run --verbose
```

**Analyze Code**
```bash
flutter analyze
```

---

## 📄 License

This project is created for Infinitesimul Flutter Development Test.

---

## 🎉 Ready to Run!

```bash
flutter pub get && flutter run
```

That's it! The app will launch with video playing and text overlay animating.
