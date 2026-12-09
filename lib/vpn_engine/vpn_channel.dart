import 'package:flutter/services.dart';

class VpnChannel {
  static const _channel = MethodChannel('splendvpn/vpn');

  Future<bool> get isSupported async =>
      await _channel.invokeMethod<bool>('isSupported') ?? false;

  Future<void> start(String config) =>
      _channel.invokeMethod<void>('startVpn', {'xrayJson': config});

  Future<void> stop() => _channel.invokeMethod<void>('stopVpn');

  Future<String> getState() async =>
      await _channel.invokeMethod<String>('getVpnState') ?? 'disconnected';

  Future<List<Map<String, dynamic>>> getInstalledApps() async {
    final raw = await _channel.invokeMethod<List<dynamic>>('getInstalledApps');
    return (raw ?? const []).whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item)).toList();
  }
}
