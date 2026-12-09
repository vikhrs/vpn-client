# Architecture

- lib/core: constants, URL allowlist and theme definitions.
- lib/data/models: subscription and server-node models.
- lib/data/services: HTTP API, JSON parser and encrypted storage.
- lib/vpn_engine: MethodChannel, Xray config builder and ping probes.
- lib/ui: onboarding, scanner, home, settings and split-tunnel UI.
- android: Activity permission flow, Android VpnService and libXray bridge.
- windows and ios: native integration scaffolds.

Flow: validate exact URL locally -> HTTPS GET -> parse server JSON -> save metadata securely -> build selected outbound config -> request VPN permission -> Android TUN + libXray.

The allowlist is not a trust guarantee for server data. TLS validation stays enabled; JSON is parsed strictly.
