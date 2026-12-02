# Flutter Deep Linking — Custom Scheme + App Links (no plugin)

> Deep linking implemented from scratch with a native `MethodChannel` bridge — handles cold-start and warm links on Android, then routes with GetX.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Kotlin](https://img.shields.io/badge/Kotlin-7F52FF?logo=kotlin&logoColor=white)
![GetX](https://img.shields.io/badge/GetX-state%20%26%20routing-8A2BE2)

📄 Concept notes: [DeepLinking concept.pdf](DeepLinking%20concept.pdf)

## What it shows

- **Custom URL scheme** — `myapp://magic?msg=hello`
- **HTTPS App Links** — `https://example.com/magic?msg=hello`
- **Cold start** — app launched by the link; Dart asks native for the initial link (`getInitialLink`)
- **Warm start** — app already running; native forwards new intents (`onNewIntent`) to Dart
- **Routing** — `DeepLinkService` parses the URI and hands it to `AuthController`, which navigates with `Get.offAllNamed('/home', arguments: {...})`
- Broadcast `Stream<Uri>` so any part of the app can react to incoming links

No `uni_links` / `app_links` dependency — useful for understanding what those plugins do under the hood.

## Flow

```
Link tapped
   │
   └─ Android intent-filter ─► MainActivity (Kotlin)
                                    │
                                    ▼
                    MethodChannel('deeplink_channel')
                                    │
                                    ▼
          DeepLinkService (Dart) ─► AuthController ─► /home
```

## Project Structure

```
lib/
├── main.dart
├── service/deeplink_service.dart   # MethodChannel, initial link, URI parsing, stream
├── controller/auth_controller.dart # GetX controller handling the link
└── page/
    ├── login_page.dart
    └── home_page.dart              # shows the message received from the link
android/app/src/main/kotlin/.../MainActivity.kt
ios/Runner/Info.plist               # myapp:// URL scheme registered
```

## Android setup (`AndroidManifest.xml`)

```xml
<intent-filter>
  <action android:name="android.intent.action.VIEW" />
  <category android:name="android.intent.category.DEFAULT" />
  <category android:name="android.intent.category.BROWSABLE" />
  <data android:scheme="myapp" android:host="magic" />
</intent-filter>

<!-- set autoVerify="true" once assetlinks.json is hosted on your domain -->
<intent-filter android:autoVerify="false">
  <action android:name="android.intent.action.VIEW" />
  <category android:name="android.intent.category.DEFAULT" />
  <category android:name="android.intent.category.BROWSABLE" />
  <data android:scheme="https" android:host="example.com" android:pathPrefix="/magic" />
</intent-filter>
```

## Test it

```bash
flutter pub get && flutter run

# Android
adb shell am start -a android.intent.action.VIEW -d "myapp://magic?msg=HelloFromADB"
```

> **iOS status:** the `myapp` URL scheme is registered in `Info.plist`; the native `deeplink_channel` handler in `AppDelegate.swift` (`application(_:open:options:)` / `continue userActivity`) is the next step.

## Production checklist

- Implement the iOS side of `deeplink_channel` in `AppDelegate.swift`
- Host `/.well-known/assetlinks.json` (Android) and `apple-app-site-association` (iOS), then enable `autoVerify` / Associated Domains
- Validate and sanitise every query parameter before acting on it
- Treat magic-link tokens as single-use and short-lived; exchange them server-side

## Author

**Anand G** — Flutter Developer · [GitHub](https://github.com/AnbuAnan)
