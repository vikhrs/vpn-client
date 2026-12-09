# SplendVPN

Flutter client UI for official SplendVPN subscriptions. Android is the first target.

## Project foundation
- Strict allowlist: only https://splend-vpn.online:2096/spvpn/<ID>; checked before network access.
- QR and clipboard onboarding; HTTPS JSON subscription retrieval and response-header parsing.
- Xray JSON VLESS parsing, secure storage, eight themes and server-selection UI.
- Shared Flutter UI with platform build scaffolds for Android, Windows and iOS.

## App icon
The exact source image `1796854155409.jpg` is used by `flutter_launcher_icons` for Android, iOS and Windows. Do not replace it with a generated or substituted image.

## Build UI packages
Requirements: Flutter 3.50.2 (Dart 3.13+), JDK 17, Android SDK and Gradle 8.11.1.

```bash
flutter pub get
dart run flutter_launcher_icons
flutter analyze
flutter test
flutter build apk --release
```

GitHub Actions also creates Windows x64 and unsigned iOS UI artifacts. iOS installation requires Apple signing and provisioning.

## VPN engine status
The current CI packages are UI builds only. They do not include a verified, production-ready VPN tunnel. Android's native service expects libXray, and the iOS PacketTunnel and Windows runner still need platform VPN integration, signing/entitlements and real-device validation. Do not distribute these UI packages as working VPN clients.

## Subscription JSON contract
Accepts a full Xray config with outbounds, an object containing servers/nodes/outbounds, or arrays of these. Only valid VLESS outbounds are displayed. Each outbound needs protocol=vless and settings.vnext[0].address/port/users[0].id. Name priority: remarks, name, ps, tag. A missing tag is generated locally.

Reads subscription-userinfo (upload/download/total/expire), profile-title and profile-update-interval. Redirects are rejected, TLS verification stays enabled, and subscription responses are capped at 5 MiB.

Never disable TLS verification. Subscription URLs are bearer-like credentials stored in platform secure storage; do not log them. Do not commit signing keys or local SDK paths.
Application code: MIT. Xray-core/libXray and external GeoData retain upstream licenses.
