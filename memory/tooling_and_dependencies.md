# Tooling, Plugins & Dependencies

## Flutter & Dart Environment
- **Flutter SDK:** `3.50.2` (stable channel, Dec 2026)
- **Dart SDK:** `3.14.2` (stable)
- **Package Constraints (`pubspec.yaml`):**
  - `sdk: ^3.13.7`
  - `flutter: '>=3.3.0'`

## Dart / Flutter Dependencies
### Root Package (`pubspec.yaml`)
- `flutter` (SDK)
- `material_ui: ^1.14.0` (decoupled Material UI package replacing deprecated `package:flutter/material.dart` for Flutter 3.47+ / 3.50+)
- Dev dependencies:
  - `flutter_test` (SDK)
  - `flutter_lints: ^6.0.0`

### Example App (`example/pubspec.yaml`)
- `flutter` (SDK)
- `material_ui: ^1.14.0`
- `glass_of_litchi` (`path: ../`)
- `cupertino_icons: ^2.0.0`
- Dev dependencies:
  - `integration_test` (SDK)
  - `flutter_test` (SDK)
  - `flutter_lints: ^6.0.0`

## Android Tooling (`example/android/`)
- **Android Gradle Plugin (`com.android.application`):** `9.5.3` (`example/android/settings.gradle.kts`)
- **Kotlin Gradle Plugin (`org.jetbrains.kotlin.android`):** `2.5.0` (`example/android/settings.gradle.kts`)
- **Flutter Plugin Loader (`dev.flutter.flutter-plugin-loader`):** `1.0.0`
- **Gradle Wrapper:** `9.9.4` (`gradle-9.9.4-bin.zip` in `example/android/gradle/wrapper/gradle-wrapper.properties`)
- **Compile SDK:** `37` minor API level `1` (`compileSdk { version = release(37) { minorApiLevel = 1 } }` in `example/android/app/build.gradle.kts`)
- **Java / Kotlin JVM Target:** `JavaVersion.VERSION_17` / `JvmTarget.JVM_17`
- **Application ID / Namespace:** `com.cavernlabs.glass.of.litchi.glass_of_litchi_example`
- **Gradle Properties (`example/android/gradle.properties`):**
  - `org.gradle.jvmargs=-Xmx8G -XX:MaxMetaspaceSize=4G -XX:ReservedCodeCacheSize=512m -XX:+HeapDumpOnOutOfMemoryError`
  - `android.useAndroidX=true`
  - `android.newDsl=false`, `android.builtInKotlin=false` (Flutter template compatibility flags)

## iOS Tooling (`example/ios/`)
- **Deployment Target:** `IPHONEOS_DEPLOYMENT_TARGET = 15.0` (`Runner.xcodeproj/project.pbxproj`)
- **Swift Version:** `5.0`

## Linting & Code Quality Conventions
- Root `analysis_options.yaml` includes `package:flutter_lints/flutter.yaml` and enforces **`public_member_api_docs`** — every public class, constructor, method, and property in `lib/` must have dartdoc comments.
- Imports in `lib/` and `example/lib/` use `package:material_ui/material_ui.dart` rather than `package:flutter/material.dart`.

## Verification Commands
```sh
# Analyze library and example
flutter analyze
(cd example && flutter analyze)

# Run library unit & widget tests
flutter test

# Run example widget tests
(cd example && flutter test)

# Verify Android Gradle configuration
(cd example/android && ./gradlew help)
```
