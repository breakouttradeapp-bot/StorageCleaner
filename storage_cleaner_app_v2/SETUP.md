# Storage Cleaner – Setup Checklist

## 1. AdMob IDs  ← required before publishing

Replace all placeholders with your real IDs from https://admob.google.com

| File | Placeholder | Replace with |
|------|-------------|-------------|
| `android/app/src/main/AndroidManifest.xml` | `YOUR_ADMOB_APP_ID` | Your AdMob App ID (e.g. `ca-app-pub-XXXXXXXXXXXXXXXX~XXXXXXXXXX`) |
| `lib/services/ad_service.dart` | `_bannerAdUnitId = ''` | Your Banner Ad Unit ID |
| `lib/services/ad_service.dart` | `_interstitialAdUnitId = ''` | Your Interstitial Ad Unit ID |
| `lib/services/ad_service.dart` | `_rewardedAdUnitId = ''` | Your Rewarded Ad Unit ID |

> Until you set these, ads are simply disabled – the app will still run fine.

## 2. App Store Review ID (optional)

In `lib/screens/success_screen.dart` find `openStoreListing()` and set your
Play Store package name as the `appStoreId` parameter once the app is published.

## 3. Poppins font (optional)

Download the Poppins font files from Google Fonts and place them in
`assets/fonts/`. Then uncomment the `fonts:` block in `pubspec.yaml`.
The app uses `google_fonts` as a runtime fallback so this is not required.

## 4. Build

```bash
flutter pub get
flutter build apk --release
```
