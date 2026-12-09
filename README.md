# SplendVPN

Flutter client for official SplendVPN subscriptions. Android is the first VPN-engine target.

## Project foundation
- Strict allowlist: only https://splend-vpn.online:2096/spvpn/<ID>; checked before network access.
- QR and clipboard onboarding; HTTPS JSON subscription retrieval and response-header parsing.
- Xray JSON VLESS parsing, secure storage, eight themes and server-selection UI.
- Android uses the pinned upstream libXray engine and an Android TUN service.
- Russian direct-routing mode uses Xray GeoIP Lite and GeoSite Standard datasets.

## App icon
The exact source image `1796854155409.jpg` is used by `flutter_launcher_icons` for Android, iOS and Windows. Do not replace it with a generated or substituted image.

## Build
Requirements: Flutter 3.50.2 (Dart 3.13+), JDK 17, Android SDK/NDK, Go, Python 3 and Gradle 8.11.1.

GitHub Actions builds Android with libXray and downloads the latest XTLS GeoIP Lite and GeoSite Standard files. Both compressed downloads are SHA-256 verified, decompressed, and packaged as Android app assets. At runtime, the app copies them to its private resource directory and configures Xray to load them.

The same workflow creates Windows x64 and unsigned iOS UI artifacts. Windows and iOS are not yet integrated with a native VPN tunnel. iOS installation also requires Apple signing and provisioning.

## Russian direct routing
When enabled, Xray routes `geoip:ru`, `geosite:located-in-ru`, and private-network traffic through the direct outbound; all remaining traffic continues through the selected VPN server. GeoData is supplied by XTLS/Xray-rules-dat and refreshed when a new Android package is built.

## Subscription JSON contract
Accepts a full Xray config with outbounds, an object containing servers/nodes/outbounds, or arrays of these. Only valid VLESS outbounds are displayed. Each outbound needs protocol=vless and settings.vnext[0].address/port/users[0].id. Name priority: remarks, name, ps, tag. A missing tag is generated locally.

Reads subscription-userinfo (upload/download/total/expire), profile-title and profile-update-interval. Redirects are rejected, TLS verification stays enabled, and subscription responses are capped at 5 MiB.

Never disable TLS verification. Subscription URLs are bearer-like credentials stored in platform secure storage; do not log them. Do not commit signing keys or local SDK paths.
Application code: MIT. Xray-core/libXray and external GeoData retain upstream licenses.
