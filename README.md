# GoTrack Cam 🎥📍

A production-ready cross-platform Flutter app for video recording with real-time GPS tracking, HUD overlay, live map, and data export.

## Features

- **Video Recording** — Full camera control with start/stop recording
- **GPS Tracking** — Continuous high-accuracy tracking with Kalman filter smoothing
- **Real-time HUD** — GoPro-style overlay showing REC status, GPS coordinates, speed, accuracy, altitude
- **Live Map** — Google Maps with real-time polyline route drawing and auto-follow
- **GPS↔Frame Sync** — Linear interpolation to get GPS data for any video frame timestamp
- **Export** — JSON, GPX (GPS Exchange Format), KML (Google Earth)
- **Video Metadata** — Embed GPS metadata into MP4 via FFmpeg
- **Re-encode** — Export processed video with H.264/AAC codecs

## Tech Stack

| Component | Package |
|-----------|---------|
| Camera | `camera` |
| GPS | `geolocator` + `permission_handler` |
| Maps | `google_maps_flutter` |
| FFmpeg | `ffmpeg_kit_flutter` |
| State | `ValueNotifier` + `Stream` |
| GPS Smoothing | Custom Kalman filter |

## Project Structure

```
lib/
├── main.dart                          # App entry point + bottom navigation
├── core/
│   ├── camera/
│   │   ├── camera_state.dart          # Recording state model
│   │   └── camera_service.dart        # CameraController wrapper
│   ├── gps/
│   │   ├── gps_point.dart             # GPS data model
│   │   ├── kalman_filter.dart         # 1D Kalman filter
│   │   └── gps_service.dart           # GPS tracking service
│   ├── interpolation/
│   │   └── gps_interpolator.dart      # Frame↔GPS sync interpolation
│   └── fusion/
│       └── sync_controller.dart       # Session fusion controller
├── features/
│   ├── recorder/
│   │   ├── recorder_controller.dart   # Recording session orchestrator
│   │   └── recorder_screen.dart       # Camera + HUD screen
│   ├── map_live/
│   │   ├── live_map_controller.dart   # Map state controller
│   │   └── live_map_screen.dart       # Google Maps screen
│   └── export/
│       ├── export_service.dart        # JSON/GPX/KML export
│       ├── ffmpeg_service.dart        # FFmpeg metadata embedding
│       └── export_screen.dart         # Export UI
└── ui/
    ├── hud/
    │   └── hud_overlay.dart           # GoPro-style HUD widget
    └── theme/
        └── app_theme.dart             # Dark theme configuration
```

## Setup

### Prerequisites

- Flutter SDK >= 3.2.0
- Xcode (for iOS)
- Android Studio (for Android)
- A physical device (camera + GPS require real hardware)

### Google Maps API Key

1. Get an API key from [Google Cloud Console](https://console.cloud.google.com/)
2. Enable **Maps SDK for Android** and **Maps SDK for iOS**
3. Replace `YOUR_API_KEY_HERE` in:
   - `android/app/src/main/AndroidManifest.xml` (line with `com.google.android.geo.API_KEY`)
   - `ios/Runner/AppDelegate.swift` (line with `GMSServices.provideAPIKey`)

### Install Dependencies

```bash
flutter pub get
```

## Run

```bash
# On connected device
flutter run

# Specify device
flutter run -d <device_id>
```

## Build

### Android APK

```bash
# Debug
flutter build apk --debug

# Release
flutter build apk --release

# Split APKs by ABI (smaller size)
flutter build apk --split-per-abi --release
```

### iOS (TestFlight)

```bash
# Build IPA
flutter build ipa --release

# The IPA will be at build/ios/ipa/gotrack_cam.ipa
# Upload to App Store Connect using Transporter or:
xcrun altool --upload-app --type ios -f build/ios/ipa/gotrack_cam.ipa --apiKey <KEY> --apiIssuer <ISSUER>
```

## Platform Permissions

### Android (`AndroidManifest.xml`)
- `CAMERA` — Video recording
- `RECORD_AUDIO` — Audio capture
- `ACCESS_FINE_LOCATION` — GPS tracking
- `ACCESS_COARSE_LOCATION` — GPS fallback
- `WRITE_EXTERNAL_STORAGE` — File export

### iOS (`Info.plist`)
- `NSCameraUsageDescription` — Camera access
- `NSMicrophoneUsageDescription` — Microphone access
- `NSLocationWhenInUseUsageDescription` — Location tracking
- `NSLocationAlwaysAndWhenInUseUsageDescription` — Background location

## Architecture

- **SOLID principles** — Single responsibility per service class
- **Layer separation** — Core (services/utils) → Features (business logic) → UI
- **Reactive state** — `ValueNotifier` + `Stream` for real-time updates
- **GPS smoothing** — 1D Kalman filter on lat/lon coordinates
- **Frame sync** — Binary search + linear interpolation for timestamp-based GPS lookup

## License

MIT
