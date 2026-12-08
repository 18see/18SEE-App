# Play listing draft — 18SEE

Organisers still need to approve this copy. Icons on a release install were not checked on a phone in this pass (`adb devices` was empty).

## Short description

Programme, announcements, and attendance for the 18th Symposium on Earthquake Engineering at IIT Roorkee.

## Full description

18SEE is the attendee app for the 18th Symposium on Earthquake Engineering, 10–12 December 2026, at the Department of Earthquake Engineering, IIT Roorkee.

Sign in with the registration number from your confirmation. Read announcements, the programme, campus directions, medical contacts, and the FAQ. Message the organising team. Show your attendance QR from My account.

Organisers scan those QR codes, mark on-site registration and each symposium day, and export the attendance list.

## Permission copy

Use these sentences in the store listing and on the device prompts.

**Camera.** 18SEE uses the camera to scan attendance QR codes and to take badge or announcement photos.

**Photo library.** 18SEE uses your photo library so you can attach a badge photo or a picture to a message or announcement.

iOS shows those sentences. They are `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription` in `ios/Runner/Info.plist`.

Android’s system dialog uses its own wording (“take pictures and record video”, or the photo picker). The app does not request broad photo-library access. `image_picker` uses the system photo picker. `AndroidManifest.xml` requests `CAMERA` for the QR scanner and the badge camera, plus notification permissions for local meal and session reminders.

## Icons

- Android launcher icons are the `mipmap-*/ic_launcher.png` files. API 26 and newer use the adaptive icon in `mipmap-anydpi-v26/ic_launcher.xml` (institute blue background `#0B3A6A`).
- iOS uses `ios/Runner/Assets.xcassets/AppIcon.appiconset`.

A release install on a phone is still required before calling the icons approved.

## Privacy

Publish `docs/privacy-policy.md` at a URL and paste that URL into Play Console. Do not submit until an organiser has approved the text.
