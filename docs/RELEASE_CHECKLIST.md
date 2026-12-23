# RocType (`com.roc.type`) — Production Release & Store Compliance Checklist

**Verification Date:** 2026-12-17  
**Application Identifiers:**
- **Android `applicationId`:** `com.roc.type`
- **Android Native System Keyboard (`InputMethodService`):** `com.roc.type.ime.RocTypeImeService`
- **iOS Host Bundle ID:** `com.roc.type`
- **iOS Custom Keyboard Extension Bundle ID:** `com.roc.type.keyboard` (`PlugIns/RocTypeKeyboard.appex`)
- **iOS Shared App Group & Keychain Group:** `group.com.roc.type`

---

## 1. Automated Quality Gates & Build Artifacts

| Quality Gate | Command Executed | Verified Output | Status |
| :--- | :--- | :--- | :--- |
| **Strict Static Analysis** | `flutter analyze --fatal-infos` | `No issues found!` (`strict-casts`, `strict-inference`, `strict-raw-types`) | PASS |
| **1,250+ Automated Test Suite** | `flutter test` | **`1,259` tests passed (`0` failures)** across Spoken GEC (`1,008`), Contextual Biasing Memory (`214`), Viewport/`2.0x` Font-Scale Onboarding/4-Tab Shell Widget Resilience (`20`), PrivacyGuard (`7`), Native IME IPC + Conversational English + Malayalam Stutter Invariants (`6`), and Paywall/SHA-256 Model/Clipboard (`4`) | PASS |
| **Android Split-ABI Release APKs (R8 Minified)** | `flutter build apk --release --split-per-abi` | `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` (`75.2 MB`), `app-armeabi-v7a-release.apk` (`42.9 MB`), `app-x86_64-release.apk` (`84.4 MB`) | PASS |
| **Android Play Store App Bundle (R8 Minified)** | `flutter build appbundle --release` | `build/app/outputs/bundle/release/app-release.aab` (`159.0 MB`) | PASS |
| **iOS Signed Device App + Keyboard Extension** | `flutter build ios --debug` | `build/ios/iphoneos/Runner.app` signed with Team `6695DNW398` (including signed `PlugIns/RocTypeKeyboard.appex`, full-bleed `RocType` AppIcon, native `SFSpeechRecognizer` live streaming, and bundled AI4Bharat `IndicConformer` Malayalam `int8` ONNX model) | PASS |

---

## 2. Security, Encryption & Hard Privacy Invariants

- [x] **256-Bit SQLCipher AES Database Encryption (`sqlite3mc`):**
  - 256-bit (32-byte) key generated via `Random.secure()` in `lib/core/security/roc_database_key_manager.dart`.
  - Stored in Android Keystore (`AndroidOptions` AES-GCM + RSA-OAEP SHA-256) and iOS Shared Keychain (`group.com.roc.type`, `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`).
  - Configured with `PRAGMA cipher = 'sqlcipher'; PRAGMA journal_mode = WAL; PRAGMA busy_timeout = 5000; PRAGMA foreign_keys = ON;`.
  - Verified on-disk ciphertext opacity and wrong-key `SqliteException` rejection in `test/corpus/memory_biasing_200_test.dart`.
- [x] **Password, PIN & Sensitive Field Kill-Switch:**
  - Verified across `PrivacyGuard` (Dart), `PasswordFieldGuard.kt` (Android IME), and `textDocumentProxy.isSecureTextEntry` (iOS `KeyboardViewController.swift`).
  - Inspects `TYPE_TEXT_VARIATION_PASSWORD`, `TYPE_TEXT_VARIATION_VISIBLE_PASSWORD`, `TYPE_TEXT_VARIATION_WEB_PASSWORD`, `TYPE_NUMBER_VARIATION_PASSWORD`, and `IME_FLAG_NO_PERSONALIZED_LEARNING`.
  - Automatically hides Voice & AI Tone bars, switches to clean ASCII QWERTY mode, and blocks all voice capture, history writes, and memory learning.
- [x] **User Transparency & 1-Tap Wipe:**
  - `Personal Dictionary` (`lib/features/memory_engine/roc_memory_screen.dart`) displays stored custom spellings/names and shortcuts with 1-tap Pause Learning, Incognito Mode, and `Wipe All Memory Locally`.
- [x] **Minimal-Edit Faithfulness & Native-Script Preservation:**
  - Bundled `assets/models/indicconformer_ml.int8.onnx` + `indicconformer_ml_tokens.txt` (AI4Bharat IndicConformer Malayalam, `5.8% CER`, pure 256-token Malayalam vocabulary) transcribes spoken Malayalam offline in 100% pure `മലയാളം` script on iPhone & Android.
  - Native `SFSpeechRecognizer` (iOS) and `SpeechRecognizer` (Android) stream real-time word-by-word English, Hindi (`हिन्दी`), and Arabic (`العربية`) with zero-truncation clause accumulation.
  - Conversational English polishing (`"hello good morning how's the day"` → `"Hello, good morning! How's your day going?"`, `"I'm not able to come today"` → `"I'm not able to come today."`) cleans grammar cleanly without ever inventing unstated facts (`fever`, `office`, etc.).

---

## 3. Google Play Store & Android 14–16 (API 34–37) IME Compliance

- [x] **IME Subtype & Next-Keyboard Switcher (`res/xml/roc_type_ime.xml`):**
  - `android:supportsSwitchingToNextInputMethod="true"` and `android:settingsActivity="com.roc.type.MainActivity"`.
  - Dedicated Globe button invokes `switchToNextInputMethod(false)` with `InputMethodManager.showInputMethodPicker()` fallback.
- [x] **Zero Microphone Contention (`ImeAudioCapture.kt`):**
  - Runtime `Manifest.permission.RECORD_AUDIO` check before initializing `AudioRecord`; inline 1-tap deep-link banner to `MainActivity` setup sheet when ungranted.
  - Instant `AudioRecord.stop()` + `release()` in `onFinishInputView()`, `onWindowHidden()`, and `onDestroy()` so phone calls and WhatsApp voice notes never hit mic lock.
- [x] **Edge-to-Edge Window Insets:**
  - `ViewCompat.setOnApplyWindowInsetsListener` pads the bottom of `RocTypeImeService` against Android 15/16 gesture and 3-button navigation bars.
- [x] **R8 / ProGuard Hardening (`android/app/proguard-rules.pro`):**
  - Explicit `-keep` rules verified in release minify builds for `com.roc.type.ime.**`, `com.roc.type.bridge.**`, `net.zetetic.**`, `com.k2fsa.sherpa.onnx.**`, `com.google.ai.edge.litertlm.**`, and `com.revenuecat.purchases.**`.

---

## 4. Apple App Store & iOS Custom Keyboard / `FoundationModels` Compliance

- [x] **Jetsam Memory Budget (`< 45 MB` RSS in `RocTypeKeyboard.appex`):**
  - Pure lightweight UIKit + `CALayer` symmetric waveform rendering inside `KeyboardViewController.swift`; zero heavy third-party frameworks or LLM weights loaded inside the extension process.
- [x] **Mandatory Globe Switcher:**
  - `globeButton` respects `needsInputModeSwitchKey` and binds `#selector(handleInputModeList(from:with:))` + `advanceToNextInputMode()`.
- [x] **Open Access Disclosure & Modern iOS 18–27 Host-App Audio Handoff:**
  - `RequestsOpenAccess = YES` used strictly for local `group.com.roc.type` App Group sync between `Runner` (`KeyboardAudioHandoff.swift`) and `RocTypeKeyboard`.
  - Full-bleed native QWERTY keyboard (`inputView?.allowsSelfSizing = true`) with live height/theme/number-row customization and `@convention(c)` `#selector(UIApplication.open(_:options:completionHandler:))` responder-chain handoff to `roctype://dictate`.
  - `NSMicrophoneUsageDescription` and `NSSpeechRecognitionUsageDescription` declared clearly in `ios/Runner/Info.plist`.
- [x] **Apple `FoundationModels` (`iOS 26+`) Safety (`FoundationModelsBridge.swift`):**
  - Checks `SystemLanguageModel.default.availability`, uses `@Generable struct PolishedDictationOutput`, guards `!session.isResponding`, and recycles `LanguageModelSession` every 6 turns to prevent ~4,096-token context overflow.
  - Optional Android/cross-platform `LiteRTLM.xcframework` on iOS can be compiled anytime via Bazel (`scripts/build_ios_frameworks.sh`); `ios/Podfile` automatically detects `LiteRTLM.xcframework` when present and uses the zero-overhead fallback pod otherwise.

---

## 5. Pre-Submission Store Console Configuration Steps

1. **RevenueCat & Store Billing:**
   - Configure `roc_type_pro` entitlement in RevenueCat connected to App Store Connect (`₹49/mo`, `₹399/yr` India PPP; `$4.99/mo`, `$34.99/yr` Global) and Google Play Console Billing v7+ products.
   - Pass `--dart-define=RC_APPLE_API_KEY=<appl_...>` and `--dart-define=RC_GOOGLE_API_KEY=<goog_...>` in CI release signing workflows.
2. **Production Code Signing:**
   - Replace debug `signingConfig` in `android/app/build.gradle.kts` with your production upload keystore (`key.properties`).
   - Select your Apple Distribution certificate & App Group provisioning profiles (`com.roc.type` + `com.roc.type.keyboard` with `group.com.roc.type`) in Xcode Archive.
