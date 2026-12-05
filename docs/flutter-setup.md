# Flutter setup on this machine

This repository is the future app. It does not contain a Flutter project yet. Follow the course in other small projects first, then come back here.

The SDK, Android SDK, and editors live outside this repo. Nothing in this guide installs or changes Visual Studio Code.

## What you can run here

| Target | On this Linux machine |
| --- | --- |
| Android emulator (Pixel_4) | Yes |
| Android phone over USB | Yes, after USB debugging |
| Chrome (web) | Yes |
| Linux desktop | Yes, after the desktop packages from this setup |
| iOS simulator or device | No. Building and running iOS needs a Mac with Xcode |

The Dart code you write is the same for iOS and Android. You can keep iOS in `pubspec.yaml` and build it later on a Mac. `flutter doctor` on this machine does not offer an iOS toolchain.

## Where things are

- Flutter SDK: `/home/darshan/development/flutter` (stable 3.50.0, Dart 3.14.0). GitHub’s clone was too slow to finish, so this is the official stable archive, which is still a git checkout of the `stable` branch. `flutter upgrade` works from that checkout.
- Dart and Flutter binaries: `/home/darshan/development/flutter/bin`
- Android SDK: `/home/darshan/Android/Sdk` (`ANDROID_HOME`)
- Android Studio JDK used by Flutter: `/opt/android-studio/jbr`
- Emulator already created: `Pixel_4` (Android 37, x86_64, Play Store image)
- Cursor settings: `~/.config/Cursor/User/settings.json` (`dart.flutterSdkPath` points at the SDK above)
- Neovim config: `~/.config/nvim/lua/plugins/flutter.lua`

`~/.bashrc` prepends the Flutter SDK and the Android command-line tools to `PATH`:

```bash
export ANDROID_HOME=$HOME/Android/Sdk
export PATH="$HOME/development/flutter/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/emulator:$ANDROID_HOME/tools:$ANDROID_HOME/tools/bin:$ANDROID_HOME/platform-tools:$PATH"
```

Open a new terminal after changing that file. `which flutter` should print `/home/darshan/development/flutter/bin/flutter`.

The old Snap Flutter (`/snap/bin/flutter`, Flutter 3.41.8 from April 2026) was removed so it cannot shadow this SDK. The first Snap launch also took about three minutes. The SDK in `~/development/flutter` does not have that wrapper.

## flutter doctor

```bash
flutter doctor -v
```

You want checkmarks for:

- Flutter
- Android toolchain
- Chrome
- Linux toolchain, once `clang`, `cmake`, `ninja`, and GTK 3 dev libraries are installed
- Connected device (Chrome, Linux, and the emulator when it is running)

Android licenses are accepted with:

```bash
flutter doctor --android-licenses
```

iOS cannot be built here. Desktop and emulator graphics use software rendering (`llvmpipe`), so they will not use the GPU. KVM still speeds up the emulator CPU. Your user was added to the `kvm` group; **log out and back in** before judging emulator speed. Until you do, `groups` will not list `kvm`.

## Course commands

Create a practice app somewhere other than this repo, for example:

```bash
cd ~/Desktop
flutter create my_first_app
cd my_first_app
flutter pub get
```

See what you can run on:

```bash
flutter devices
flutter emulators
```

Launch the existing emulator, wait until it finishes booting, then run:

```bash
flutter emulators --launch Pixel_4
flutter devices
flutter run
```

Pick a target without the emulator:

```bash
flutter run -d chrome
flutter run -d linux
flutter run -d emulator-5554
```

While `flutter run` is attached to the app:

| Key | Action |
| --- | --- |
| `r` | Hot reload (keep state, apply code changes) |
| `R` | Hot restart (restart the app, state is lost) |
| `q` | Quit |
| `h` | Help for the other keys |

Other commands you will use constantly:

```bash
flutter pub get          # after editing pubspec.yaml
flutter pub add <pkg>    # add a package
flutter analyze          # static analysis
flutter test             # unit and widget tests
flutter clean            # when the build is stuck
flutter build apk        # release APK for Android
flutter upgrade          # move this stable checkout forward
```

A physical Android phone: enable Developer options and USB debugging, plug it in, accept the prompt on the phone, then:

```bash
adb devices
flutter devices
flutter run
```

## Cursor

Extensions are already installed: **Flutter** (`Dart-Code.flutter`) and **Dart** (`Dart-Code.dart-code`). Cursor is the editor these steps use. The shortcuts match the VS Code steps in most Flutter courses.

| Action | How |
| --- | --- |
| Extensions | `Ctrl+Shift+X` |
| Command Palette | `Ctrl+Shift+P` |
| New practice project | Command Palette → `Flutter: New Project` |
| Check the toolchain | Command Palette → `Flutter: Run Flutter Doctor` |
| Choose a device | The device picker in the status bar (bottom right) before Run |
| Run or debug | `F5`, or Run → Start Debugging |
| Hot reload | The lightning bolt while a debug session is active, or save if hot reload on save is on |
| Hot restart | Command Palette → `Flutter: Hot Restart` |

`dart.flutterSdkPath` is set to `/home/darshan/development/flutter`, so Cursor finds the SDK even when a window was opened before `PATH` was updated. Reload the window after the SDK clone finishes (`Ctrl+Shift+P` → `Developer: Reload Window`) if the Flutter commands are missing.

## Neovim

Config file: `~/.config/nvim/lua/plugins/flutter.lua`.

This uses `flutter-tools.nvim`, which starts the Dart language server itself. LazyVim’s `lang.dart` extra is **not** enabled, because that extra would start a second `dartls`.

Open Neovim inside a Flutter project (`pubspec.yaml` in the root, or a `lib/*.dart` file). Leader is `Space`.

| Keys | Command | What it does |
| --- | --- | --- |
| `Space F u` | `:FlutterRun` | Run on the selected device. Same session as `flutter run`: press `r`, `R`, or `q` in that terminal. |
| `Space F r` | `:FlutterReload` | Hot reload |
| `Space F R` | `:FlutterRestart` | Hot restart |
| `Space F q` | `:FlutterQuit` | Quit the running app |
| `Space F d` | `:FlutterDevices` | Pick a device |
| `Space F e` | `:FlutterEmulators` | Pick an emulator (Pixel_4 is the one already created) |
| `Space F o` | `:FlutterOutlineToggle` | Widget outline |
| `Space F p` | `:FlutterPubGet` | `flutter pub get` |

`Space` then `F` shows this group in which-key.

Editing:

- Format on save uses `dart format` from this SDK (`conform` formatter `dart_format`). Manual format is `Space c f`.
- Diagnostics and completion come from the Dart analysis server bundled with the SDK.
- Widget guides draw guides in the buffer for widget structure.
- Tests use the existing Neotest keys, with `neotest-dart` calling this Flutter binary:
  - `Space t t` run tests in the file
  - `Space t r` run the test nearest the cursor
  - `Space t T` run all tests
  - `Space t o` show test output
- Debug uses the existing DAP keys (`Space d d` to launch). Flutter registers a Dart debug adapter through `flutter debug_adapter`. `Space F u` stays a normal `flutter run` session so hot reload keys keep working. Use `Space t d` to debug the nearest test.

If a plugin did not install, run `:Lazy` and then `S` to sync. The Dart treesitter parser installs from `ensure_installed` on the next startup.

## If something breaks

```bash
which flutter
flutter --version
flutter doctor -v
flutter devices
adb devices
```

- `flutter` still points at `/snap/bin/flutter`: open a new terminal. The git SDK directory must come first on `PATH`.
- Android licenses: `flutter doctor --android-licenses` and accept each one.
- Emulator is slow or will not start: log out and back in so the `kvm` group applies, then `flutter emulators --launch Pixel_4`. Graphics stay on `llvmpipe`.
- Linux desktop build fails: confirm `clang++`, `cmake`, `ninja`, and `pkg-config --exists gtk+-3.0`.
- Cursor cannot find Flutter: confirm `dart.flutterSdkPath` and reload the window.
- Neovim has no Flutter commands: open a `.dart` file or run `:FlutterRun` so `flutter-tools` loads, then `:Lazy sync` if the plugin is missing.
