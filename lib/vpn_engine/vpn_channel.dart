import 'dart:async';
import 'package:flutter/services.dart';

class VpnChannel {
  static const _channel = MethodChannel('splendvpn/vpn');

  Future<bool> get isSupported async =>
      await _channel.invokeMethod<bool>('isSupported') ?? false;

  Future<void> start(
    String config, {
    String splitMode = 'all',
    List<String> splitPackages = const [],
  }) async {
    await _channel.invokeMethod<void>('startVpn', {
      'xrayJson': config,
      'splitMode': splitMode,
      'splitPackages': splitPackages,
    });
    final deadline = DateTime.now().add(const Duration(seconds: 30));
    while (DateTime.now().isBefore(deadline)) {
      final state = await getState();
      if (state == 'connected') return;
      if (state == 'disconnected') {
        throw StateError('Не удалось запустить VPN. Проверьте разрешение и сборку libXray.');
      }
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    throw TimeoutException('Истекло время ожидания запуска VPN.');
  }

  Future<void> stop() => _channel.invokeMethod<void>('stopVpn');
  Future<String> getState() async =>
      await _channel.invokeMethod<String>('getVpnState') ?? 'disconnected';
  Future<int> ping(String config) async =>
      await _channel.invokeMethod<int>('pingNode', {'xrayJson': config}) ?? 10000;

  Future<List<Map<String, dynamic>>> getInstalledApps() async {
    final raw = await _channel.invokeMethod<List<dynamic>>('getInstalledApps');
    return (raw ?? const []).whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item)).toList();
  }
}
