# Xray GeoData

The Android CI build downloads the latest official XTLS/Xray-rules-dat GeoIP Lite and GeoSite Standard archives. It verifies each archive against its published SHA-256 sidecar, decompresses them, and packages the resulting files as:

- `geoip.dat`
- `geosite.dat`

The binary files are generated during CI rather than committed to Git, so each build can use the current upstream data without bloating repository history. The Android service installs them into its private resource directory before launching Xray.

Source: https://github.com/XTLS/Xray-rules-dat/releases/latest
