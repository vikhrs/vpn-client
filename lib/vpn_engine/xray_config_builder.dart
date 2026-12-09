import 'dart:convert';
import 'package:splend_vpn/data/models/server_node.dart';

enum RoutingMode { global, bypassRussia }

class XrayConfigBuilder {
  Map<String, dynamic> build(ServerNode node, {RoutingMode mode = RoutingMode.global}) {
    final outbound = Map<String, dynamic>.from(node.outbound);
    outbound['tag'] = 'proxy';
    final rules = <Map<String, dynamic>>[];
    if (mode == RoutingMode.bypassRussia) {
      rules.add({
        'type': 'field',
        'ip': ['geoip:private', 'geoip:ru'],
        'outboundTag': 'direct',
      });
      rules.add({
        'type': 'field',
        'domain': ['geosite:located-in-ru'],
        'outboundTag': 'direct',
      });
    }
    rules.add({
      'type': 'field',
      'inboundTag': ['tun-in'],
      'outboundTag': 'proxy',
    });
    return {
      'log': {'loglevel': 'warning'},
      'inbounds': [{
        'tag': 'tun-in', 'port': 0, 'protocol': 'tun',
        'settings': {'name': 'splendvpn-tun', 'MTU': 1500},
      }],
      'outbounds': [
        outbound,
        {'protocol': 'freedom', 'tag': 'direct'},
        {'protocol': 'blackhole', 'tag': 'block'},
      ],
      'routing': {'domainStrategy': 'IPIfNonMatch', 'rules': rules},
    };
  }

  String encode(ServerNode node, {RoutingMode mode = RoutingMode.global}) =>
      jsonEncode(build(node, mode: mode));
}
