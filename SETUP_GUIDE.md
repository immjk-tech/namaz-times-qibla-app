# Namaz Times & Qibla: Setup Guide

A Flutter (Dart) app for Android. Follow the steps in order.

## 1. What you need

| Tool | Version | Get it from |
|---|---|---|
| Flutter SDK | **3.50.x stable** (3.44 is the minimum) | https://docs.flutter.dev/get-started/install |
| Android Studio | Latest stable | https://developer.android.com/studio |
| Android phone | Android 7.0 or newer, with a USB cable | |
| Internet | Needed for the **first** build only (several GB of downloads) | |

Keep about 15 GB of free disk space.

## 2. Install the tools (once per computer)

1. **Install Android Studio** and finish its first-run wizard (keep the default "Standard" setup).
2. In Android Studio open **Settings > Languages & Frameworks > Android SDK**:
   - **SDK Platforms** tab: tick **Android API 37** and **Android API 36**.
   - **SDK Tools** tab: tick **Android SDK Command-line Tools (latest)**, **Build-Tools** and **Platform-Tools**.
   - Click **Apply**.
3. **Install the Flutter SDK.** Extract it to a simple path without spaces, for example `C:\src\flutter`, and add `C:\src\flutter\bin` to your `PATH`.
4. In Android Studio open **Settings > Plugins**, install the **Flutter** plugin (it also installs Dart), and restart.
5. **Windows only:** turn on Developer Mode (Start > search "Developer settings"). Flutter plugins need it.
6. Open a new terminal and run:

```
flutter doctor --android-licenses
flutter doctor
```

Answer `y` to the licenses. **Flutter** and **Android toolchain** must show a green tick. Warnings about Chrome or Visual Studio do not matter.

## 3. Open the project

1. Unzip the project to a simple path without spaces, for example `C:\projects\namaz_app`.
2. Android Studio > **Open** > choose the **`namaz_app`** folder (the one containing `pubspec.yaml`, **not** the `android` folder).
3. Open the terminal at the bottom of Android Studio and run:

```
flutter pub get
```

Red underlines before this command are normal.

## 4. Run on your phone

1. On the phone: **Settings > About phone**, tap **Build number** 7 times.
2. **Settings > Developer options**, turn on **USB debugging**.
3. Connect the cable and tap **Allow** on the phone.
4. Run:

```
flutter devices
flutter run
```

The first build can take 10 to 20 minutes. Later builds are much faster.

A real phone is recommended: an emulator has no real compass.

## 5. Build the APK and install it

```
flutter build apk --release
```

The APK is created at:

```
build/app/outputs/flutter-apk/app-release.apk
```

To install it on a phone:

1. Copy `app-release.apk` to the phone (USB cable, Google Drive or WhatsApp as a document).
2. Tap the file on the phone.
3. If asked, allow **Install unknown apps** for the app you opened it from.
4. Tap **Install**. If Play Protect warns about an unknown developer, choose to install anyway.

Or, with the phone connected by USB: `flutter install`.

This APK is signed with a debug key. That is fine for a semester project and for sharing with friends, but not for publishing on the Play Store.

## 6. First use

1. Choose **Use GPS location**, or **Choose country and city**.
2. Allow notifications (and location if you use GPS).
3. In **Settings**, check the calculation method, the madhhab and any minute adjustments against your local mosque.
4. Press **Test Alert** and **Test Adhan**.

For reliable alerts:
- Set the app's battery setting to **Unrestricted** (important on Xiaomi, Oppo, Vivo, Realme, Samsung). On some of these, also turn on **Autostart**.
- Alerts are prepared **14 days ahead**. Open the app at least once every two weeks.

### Using your own Adhan sound

The included `adhan.wav` is only a **short placeholder chime, not a real Adhan**.

1. Get an Adhan recording that you are allowed to use.
2. Name it `adhan.mp3` (lowercase).
3. Put it in `android/app/src/main/res/raw/` and **delete** `adhan.wav` (two files with the same name break the build).
4. Uninstall the app from the phone, then run or build again. Android remembers the old sound until the app is reinstalled.

A notification sound stops when the notification is swiped away.

## 7. Troubleshooting

| Problem | Fix |
|---|---|
| `flutter` is not recognised | Add `flutter\bin` to PATH and open a new terminal. |
| Version solving failed / requires SDK version | Run `flutter upgrade`, then `flutter pub get`. |
| Android SDK / API 37 not found | Install API 37 in SDK Manager (step 2). |
| Licenses not accepted | `flutter doctor --android-licenses` |
| "Building with plugins requires symlink support" | Turn on Windows Developer Mode. |
| Gradle download fails or times out | Check the internet connection, then run again. |
| Java version error | `flutter config --jdk-dir "C:\Program Files\Android\Android Studio\jbr"` |
| Out of memory during build | In `android/gradle.properties` change `-Xmx4G` to `-Xmx2G`. |
| Strange build errors | `flutter clean`, then `flutter pub get`, then `flutter run`. |
| Phone not listed | Use a data cable, allow USB debugging, run `flutter devices`. |
| Compass is wrong | Remove magnetic covers, move away from metal, wave the phone in a figure 8. |

If a build still fails, copy the **first** error block from `flutter run -v` and search for it, or send it to whoever is helping you.

## 8. Project structure

```
namaz_app/
  pubspec.yaml               packages and assets
  assets/data/cities.json    offline countries and cities
  lib/
    main.dart, app.dart      start of the app, theme, lifecycle
    core/                    theme and date/time formatting
    models/                  Prayer, Place, AppSettings
    logic/                   pure Dart calculations
      prayer_calculator.dart   prayer times from the sun's position
      calculation_method.dart  methods and madhhabs
      schedule.dart            current and next prayer
      qibla.dart               direction and distance to the Kaaba
      compass_math.dart        heading from the phone's sensors
      geomagnetic.dart         magnetic to true north correction
      hijri.dart               Islamic date
    services/                storage, GPS, notifications, app state
    screens/                 welcome, home, Qibla, month, tasbeeh, settings
    widgets/                 compass drawing, location buttons
  android/                   Android configuration
  test/logic_test.dart       tests for the calculations
```

Run the tests with `flutter test`.

## 9. How it works (useful for your viva)

- **Prayer times:** the sun's declination and the equation of time give solar noon. Each prayer is the moment the sun reaches a certain angle. Fajr and Isha use the twilight angles of the chosen method.
- **Asr:** starts when an object's shadow is 1 times its height plus the noon shadow (Shafi'i, Maliki, Hanbali) or 2 times (Hanafi). So **Hanbali and Shafi'i give the same time**.
- **Qibla:** the great-circle bearing from your position to the Kaaba.
- **Compass:** the accelerometer and magnetometer give the heading to magnetic north. The World Magnetic Model (WMM2025) corrects it to true north.
- **Hijri date:** based on the Umm al-Qura calendar. Local moon sighting can differ, so use the correction in Settings (-2 to +2 days).
- **State management:** a single `ChangeNotifier` (`AppController`) with `ListenableBuilder`.
- **Storage:** `shared_preferences`.
- **Offline:** times, city list, Qibla and alerts need no internet. GPS also works offline.

## 10. Good to know

- Times can differ by a few minutes from a local timetable. Use the manual adjustment.
- In far northern or southern places (beyond 65 degrees) the sun may not rise or set, so the times are approximations.
- If you travel, update the location in Settings or on the Qibla screen. It does not change by itself.
- This project is set up for **Android only**.
- Flutter 3.50 is moving Material widgets to a new package (`material_ui`). This app still uses `package:flutter/material.dart`, which works; the deprecation notice is switched off in `analysis_options.yaml`.
- City data: GeoNames (CC BY 4.0).
