# Android build

## Local requirements
- Flutter 3.50.2 / Dart 3.13+
- JDK 17 and Gradle 8.11.1
- Android SDK platform 36, Android NDK r30
- Go, Python 3 and Git
- `ANDROID_HOME` and `ANDROID_NDK_HOME` configured

## Build

```bash
flutter pub get
dart run flutter_launcher_icons
bash scripts/download_geodata.sh
./scripts/build_libxray_android.sh
flutter analyze --no-fatal-infos
flutter test
flutter build apk --release
```

The geodata script downloads XTLS GeoIP Lite and GeoSite Standard, verifies the published SHA-256 sidecars, decompresses them, and places `geoip.dat` and `geosite.dat` in Android app assets. The Android service copies them into its private files directory and sets `xray.location.asset` before starting Xray.

The libXray script builds the pinned upstream XTLS/libXray revision with its official build script and copies the resulting AAR into `android/app/libs/`. The GitHub Actions Android job performs these steps before the APK build.

The VPN service creates the Android TUN interface, registers socket protection, supplies the TUN descriptor and geodata directory to Xray, and calls the libXray run/stop API. A successful CI build confirms compilation, not a real-device connection test. Test VPN permission, DNS, IPv4/IPv6, direct Russian routing, and reconnection on physical Android devices before public release.
