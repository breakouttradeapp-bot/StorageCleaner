# Storage Cleaner – Free Space & WhatsApp Cleaner

A complete production-ready Flutter Android app for cleaning device storage, WhatsApp media, duplicate files, and large files.

---

## Features

- **WhatsApp Cleaner** – Scan and delete WhatsApp images, videos, and documents
- **Duplicate File Finder** – Detect duplicate files using hash comparison
- **Large File Finder** – List and remove files over 50MB
- **Cache Cleaner** – Guide users to clear app caches via system settings
- **Weekly Notifications** – Remind users to clean their phone every week
- **AdMob Integration** – Banner, Interstitial, and Rewarded ads
- **Dark Mode** – Auto + manual toggle
- **Rating Popup** – Prompt users to rate after successful cleaning
- **Confetti Animation** – Satisfying success experience
- **Haptic Feedback** – On cleaning completion
- **Privacy Policy Screen** – Play Store compliant
- **Onboarding Screens** – 3 slides explaining features and permissions

---

## Tech Stack

| Tool | Purpose |
|------|---------|
| Flutter (latest stable) | Framework |
| Riverpod | State management |
| google_mobile_ads | AdMob monetization |
| flutter_local_notifications | Push notifications |
| confetti | Success animation |
| permission_handler | Storage permissions |
| shared_preferences | Settings persistence |
| crypto | MD5/SHA duplicate detection |
| in_app_review | Rating prompt |
| audioplayers | Success sound |

---

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── theme/
│   └── app_theme.dart           # Colors, light/dark themes
├── models/
│   └── file_item.dart           # FileItem, ScanResult models
├── providers/
│   └── app_provider.dart        # Riverpod providers (theme, scan, storage)
├── services/
│   ├── scanner_service.dart     # File scanning logic (uses Isolates)
│   ├── ad_service.dart          # AdMob integration
│   └── notification_service.dart # Local notifications
├── screens/
│   ├── splash_screen.dart       # Animated splash (scale + fade)
│   ├── onboarding_screen.dart   # 3-slide onboarding
│   ├── home_screen.dart         # Dashboard with scan button
│   ├── scan_screen.dart         # Scanning animation screen
│   ├── result_screen.dart       # File list with multi-select
│   ├── success_screen.dart      # Confetti + success message
│   ├── reward_screen.dart       # Watch ad to unlock deep clean
│   └── privacy_policy_screen.dart # Play Store compliant policy
└── widgets/
    ├── storage_card.dart        # Storage usage card
    └── banner_ad_widget.dart    # AdMob banner widget
```

---

## Setup Instructions

### Prerequisites

1. **Flutter SDK** (3.x or latest stable)
   ```bash
   flutter --version
   ```

2. **Android Studio** or **VS Code** with Flutter extension

3. **Android device or emulator** (API 21+)

### Step 1: Install Flutter

```bash
# Download Flutter SDK
git clone https://github.com/flutter/flutter.git -b stable
export PATH="$PATH:`pwd`/flutter/bin"

# Verify installation
flutter doctor
```

### Step 2: Get Dependencies

```bash
cd storage_cleaner
flutter pub get
```

### Step 3: Add Lottie Animations (Optional but Recommended)

Download free animations from [LottieFiles](https://lottiefiles.com):
1. Search "radar scan" → save as `assets/animations/scanning.json`
2. Search "success checkmark" → save as `assets/animations/success.json`

### Step 4: Add Fonts

The app uses Google Fonts (Poppins). Either:
- Use the `google_fonts` package (already configured) – fetches automatically
- OR manually download Poppins from [Google Fonts](https://fonts.google.com/specimen/Poppins) and place TTF files in `assets/fonts/`

### Step 5: Configure AdMob

1. Create an app on [Google AdMob Console](https://admob.google.com)
2. Update `AndroidManifest.xml`:
   ```xml
   <meta-data
       android:name="com.google.android.gms.ads.APPLICATION_ID"
       android:value="ca-app-pub-XXXXXXXXXXXXXXXX~XXXXXXXXXX"/>
   ```
3. Update `lib/services/ad_service.dart` with your real ad unit IDs:
   ```dart
   static const String _bannerAdUnitId = 'ca-app-pub-XXXXXXXX/XXXXXXXX';
   static const String _interstitialAdUnitId = 'ca-app-pub-XXXXXXXX/XXXXXXXX';
   static const String _rewardedAdUnitId = 'ca-app-pub-XXXXXXXX/XXXXXXXX';
   ```

### Step 6: Run the App

```bash
# List available devices
flutter devices

# Run in debug mode
flutter run

# Run on specific device
flutter run -d <device-id>
```

### Step 7: Build Release APK

```bash
# Build APK
flutter build apk --release

# Build App Bundle (recommended for Play Store)
flutter build appbundle --release
```

The APK will be at: `build/app/outputs/flutter-apk/app-release.apk`
The AAB will be at: `build/app/outputs/bundle/release/app-release.aab`

---

## Signing for Play Store

1. Generate a keystore:
   ```bash
   keytool -genkey -v -keystore storage_cleaner.jks -keyalg RSA -keysize 2048 -validity 10000 -alias storagecleaner
   ```

2. Create `android/key.properties`:
   ```properties
   storePassword=YOUR_STORE_PASSWORD
   keyPassword=YOUR_KEY_PASSWORD
   keyAlias=storagecleaner
   storeFile=../storage_cleaner.jks
   ```

3. Update `android/app/build.gradle` to use the signing config.

---

## Play Store Checklist

- [x] Privacy Policy screen included
- [x] WhatsApp disclaimer shown
- [x] User confirmation before file deletion
- [x] No fake cleaning claims
- [x] Real file sizes shown
- [x] Storage permissions properly explained
- [x] MANAGE_EXTERNAL_STORAGE declared (requires Play Store approval)

---

## Notifications

The app schedules a **weekly reminder notification** automatically:
- Fires every 7 days at 10:00 AM
- Reminds user to clean their device
- Shows storage warning if usage is high

---

## Permissions Required

| Permission | Purpose |
|-----------|---------|
| READ_EXTERNAL_STORAGE | Scan files (Android ≤12) |
| READ_MEDIA_IMAGES | Scan images (Android 13+) |
| READ_MEDIA_VIDEO | Scan videos (Android 13+) |
| WRITE_EXTERNAL_STORAGE | Delete files (Android ≤9) |
| MANAGE_EXTERNAL_STORAGE | Full storage access (Android 10+) |
| POST_NOTIFICATIONS | Send reminders |
| SCHEDULE_EXACT_ALARM | Weekly reminders |
| INTERNET | AdMob |
| VIBRATE | Haptic feedback |

---

## Notes

- The scanning uses **Dart Isolates** for heavy operations to keep the UI smooth
- On real devices, the app scans actual WhatsApp folders
- On emulators, it shows realistic mock data for demonstration
- AdMob uses **test ad unit IDs** in debug mode automatically

---

## License

MIT License – Free to use and modify.

**Disclaimer**: This app is not affiliated with WhatsApp Inc. or Meta Platforms, Inc.
