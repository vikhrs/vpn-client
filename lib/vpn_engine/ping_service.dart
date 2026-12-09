import 'package:splend_vpn/data/models/server_node.dart';
import 'package:splend_vpn/vpn_engine/vpn_channel.dart';
import 'package:splend_vpn/vpn_engine/xray_config_builder.dart';

class PingService {
  final _channel = VpnChannel();
  final _builder = XrayConfigBuilder();

  Future<ServerNode> measure(ServerNode node) async {
    try {
      final state = await _channel.getState();
      if (state == 'connected' || state == 'connecting') return node;
      final delay = await _channel.ping(_builder.encode(node));
      return node.copyWith(pingMs: delay);
    } on Object {
      return node.copyWith(pingMs: 10000);
    }
  }

  Future<ServerNode?> best(List<ServerNode> nodes) async {
    if (nodes.isEmpty) return null;
    final results = await Future.wait(nodes.map(measure));
    results.sort((a, b) => (a.pingMs ?? 10000).compareTo(b.pingMs ?? 10000));
    return results.first;
  }
}
