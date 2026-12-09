# SplendVPN

Flutter client for official SplendVPN subscriptions. Android is the first target.

## Project foundation
- Strict allowlist: only https://splend-vpn.online:2096/spvpn/<ID>; checked before network access.
- QR and clipboard onboarding; HTTPS JSON subscription retrieval and response-header parsing.
- Xray JSON VLESS parsing, secure storage, eight themes and server-selection UI.
- Android VpnService, libXray API v3 bridge, and per-app routing modes (all / only selected / selected excluded).
- Windows/iOS integration scaffolds and build documentation.

## Build
Requirements: Flutter stable (Dart 3.8+), JDK 17, Android SDK/NDK, Go, Python 3, Git and Gradle 8.11.1.

If the Android Gradle wrapper is not present yet, generate it once:
```bash
./scripts/bootstrap_android_wrapper.sh
```

Build the official, pinned upstream libXray AAR locally:
```bash
./scripts/build_libxray_android.sh
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```
APK: build/app/outputs/flutter-apk/app-release.apk. The AAR is not committed; the script builds the reviewed XTLS/libXray commit recorded inside it. Upstream explicitly does not guarantee API stability. Test on physical devices before release.

## Subscription JSON contract
Accepts a full Xray config with outbounds, an object containing servers/nodes/outbounds, or arrays of these. Only valid VLESS outbounds are displayed. Each outbound needs protocol=vless and settings.vnext[0].address/port/users[0].id. Name priority: remarks, name, ps, tag. A missing tag is generated locally.

Reads subscription-userinfo (upload/download/total/expire), profile-title and profile-update-interval. Redirects are rejected, TLS verification stays enabled, and subscription responses are capped at 5 MiB.

## Release limitations
The Flutter UI and Android integration are source-complete foundations, not a verified release. The generated libXray AAR, native API compatibility, TUN fd handoff, DNS/socket protection, routing and failure recovery must be validated end-to-end on devices. Android split tunneling uses the platform app allowlist/blocklist; test behavior with the exact Android versions you support. Rule mode needs verified geoip.dat and geosite.dat; no empty fake data files are included. Windows and iOS are scaffolds, not installable releases.

Never disable TLS verification. Subscription URLs are bearer-like credentials stored in platform secure storage; do not log them. Do not commit AARs, signing keys or local SDK paths.
See docs/ARCHITECTURE.md and docs/ANDROID_BUILD.md.
Application code: MIT. Xray-core/libXray and external GeoData retain upstream licenses.
