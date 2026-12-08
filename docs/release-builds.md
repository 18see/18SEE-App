# Android release builds

Debug installs are about **186 MiB** because they ship the Dart JIT, the VM, and the service protocol. That size is expected. It is not the file that goes to Play Console.

A release build compiles Dart ahead of time and keeps one ABI per download. Measured on 6 Dec 2026 with Flutter 3.50.0, app version `1.0.0+1`.

## Commands

From the `18SEE-App` directory:

```bash
flutter build appbundle --release
flutter build apk --release --split-per-abi
```

Outputs:

| File | Path |
| --- | --- |
| Play bundle (all ABIs) | `build/app/outputs/bundle/release/app-release.aab` |
| Phone APK (arm64) | `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` |
| 32-bit ARM APK | `build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk` |
| Emulator APK | `build/app/outputs/flutter-apk/app-x86_64-release.apk` |

The OPPO CPH2643 is arm64. Install that split, not the debug APK:

```bash
adb uninstall in.ac.iitr.see.see_app
adb install -r build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
adb shell monkey -p in.ac.iitr.see.see_app -c android.intent.category.LAUNCHER 1
```

Release mode has no debug banner. The first screen is the login page.

## Sizes from this build

| Artefact | Bytes | Size |
| --- | --- | --- |
| `app-release.aab` | 73,244,643 | 73.2 MB |
| `app-arm64-v8a-release.apk` | 30,532,631 | 30.5 MB |
| `app-armeabi-v7a-release.apk` | 27,205,257 | 27.2 MB |
| `app-x86_64-release.apk` | 32,826,386 | 32.8 MB |
| `app-debug.apk` (not for Play) | 195,046,882 | 186 MiB |

The arm64 release APK is the install size to compare with Settings → App info. It is inside the 20–45 MB range. Play delivers one ABI from the bundle, so a phone download tracks the matching split APK (about 30.5 MB for arm64), not the whole 73.2 MB file.

The bundle is larger because it contains all three ABIs plus native symbol files under `BUNDLE-METADATA`. Play keeps those symbols for crash reports and does not install them. Uncompressed arm64 libraries inside the bundle are 26.8 MB (`libflutter.so`, `libapp.so`, and the ML Kit barcode library).

`flutter build apk --analyze-size` was not needed. The only project asset is `assets/brand/iitr_logo.png` (978 KB). Icon fonts are already tree-shaken (Material Icons 1.6 MB → 4 KB, Cupertino Icons 258 KB → 848 bytes). The barcode models stay; the scanner uses them.

If a later arm64 APK is over 45 MB, run:

```bash
flutter build apk --analyze-size --target-platform android-arm64
```

Open the summary it prints and drop assets that the app does not load.

## Play Console

`build/app/outputs/bundle/release/app-release.aab` is the file Play Console accepts as an Android App Bundle.

This project still signs release with the debug key (`android/app/build.gradle.kts`, `signingConfig = signingConfigs.getByName("debug")`). The arm64 APK certificate is `CN=Android Debug`. Play Console rejects a bundle signed that way. Add an upload keystore before the first production upload, and keep that keystore out of git. `android/.gitignore` already ignores `key.properties`, `*.keystore`, and `*.jks`. Do not generate that keystore in the repo or commit its password.

A later check on 6 Dec 2026 still had no phone attached (`adb devices` printed an empty list), so Settings → App info and a launch without the debug banner were not checked on a device.
