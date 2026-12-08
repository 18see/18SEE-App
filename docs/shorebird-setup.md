# Shorebird free tier

Shorebird ships Dart changes to phones that already have the app, without a Play review. Native code, assets, and a Flutter engine change still need a store build.

Checked against [Shorebird pricing](https://shorebird.dev/pricing/) and the [code push overview](https://docs.shorebird.dev/code-push/) on 6 December 2026. Shorebird said plan details change on 14 December 2026. Read the pricing page again before relying on the numbers below.

## Free-tier limits (Hobby)

- Price: $0.
- Patch installs: 5,000 per month. An install is counted when a device applies a patch, not when you publish one.
- You can create as many releases and patches as you need. Those actions are not the billed unit.
- Hobby does not include overage. If the symposium would exceed 5,000 patch installs in a month, move to a paid plan or ship the fix in the next store build.
- Collaboration on Hobby is the account owner only.

A few hundred attendees, each installing a handful of patches, fits inside 5,000. A patch that every attendee installs once counts as one install per phone.

## When you still need a store upload

Run `shorebird release`, then upload the `.aab` to Play, when the change includes any of:

- Kotlin, Java, Swift, or Objective-C
- a new or updated plugin with native code
- a permission or `AndroidManifest` / `Info.plist` change
- images, fonts, or other assets
- a different Flutter version

`shorebird patch` is for Dart only, including generated localizations. The CLI warns if it sees native or asset changes.

iOS can receive Dart patches too, but the binary still has to follow Apple’s rules. Do not use a patch to change what the app is for. This project’s first store build is Android.

## What is already live without Shorebird

Supabase content (announcements, programme, FAQ, campus, medical, capacities) updates when the Table Editor changes. No patch and no store build.

## Install the CLI and create the app

On a machine that will own the Shorebird account:

```bash
curl --proto '=https' --tlsv1.2 https://raw.githubusercontent.com/shorebirdtech/install/main/install.sh -sSf | bash
shorebird login
cd 18SEE-App
shorebird init
```

`shorebird init` writes `shorebird.yaml` with an `app_id`. That id is not a secret. Commit it. Do not invent an id by hand. This repository does not contain `shorebird.yaml` yet, because the CLI was not installed and nobody was logged in when these notes were written.

Release signing is still the debug key. Create an upload keystore before `shorebird release android`, and keep it out of git. See `docs/release-builds.md`.

## Release, then patch

```bash
shorebird release android
```

Upload `build/app/outputs/bundle/release/app-release.aab` to an internal testing track and install it on a phone. That install is the one later patches apply to. A `flutter build` binary will not take Shorebird patches.

After a Dart-only fix:

```bash
shorebird patch android
```

## Check a patch on a phone

1. Install the Shorebird **release** build, not a debug APK and not a plain `flutter build apk`.
2. Note the version (`1.0.0+1` until `pubspec.yaml` changes) and the date.
3. Change a visible Dart string, for example a label on the login screen.
4. Run `shorebird patch android`.
5. Open the app once and leave it in the foreground so the patch can download. Fully close it.
6. Open it again. The new string should be there. The first launch after a patch often still shows the old UI. The second launch shows the patch.
7. Record the date, the release version, and the patch number from the Shorebird console.

No patch demo is recorded yet. The CLI was not available in this environment, so this step is still open.

## Order of updates

1. Content and copy that live in Supabase: edit the table. Phones see it on refresh.
2. Dart UI or logic: `shorebird patch android` against the release that is already installed.
3. Permissions, plugins, icons, or Flutter upgrades: `shorebird release android` and a Play upload.
