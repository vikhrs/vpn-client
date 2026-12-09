# Windows runner integration

The Flutter channel contract is defined in lib/vpn_engine/vpn_channel.dart. The production runner must implement start/stop/state/ping, launch the matching Xray Windows build and attach WinTun with elevated permissions. No executable or driver binary is included in source control. Add signed, licensed binaries only after validating their redistribution terms.
