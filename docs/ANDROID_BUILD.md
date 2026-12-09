# Android build

Install Flutter stable, Dart 3.8+, JDK 17, Android SDK/NDK, Go, Python 3 and Git. Set ANDROID_HOME.

\`\`\`bash
./scripts/build_libxray_android.sh
flutter pub get
flutter analyze
flutter test
flutter build apk --release
\`\`\`

The script uses upstream XTLS/libXray's official build script. Its documented API is API v3 with JSON requests to LibXray.invoke. Upstream warns API stability is not guaranteed. The Kotlin bridge uses reflection so source can be inspected before the AAR exists; startup reports a clear error if the AAR/API is missing.

The service creates a TUN descriptor, registers socket protection, sets xray.tun.fd in the Xray config environment, calls runXray, and calls stopXray on disconnect. Confirm this exact flow with the generated upstream AAR and real devices before shipping.
