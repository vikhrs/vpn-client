import 'package:flutter_test/flutter_test.dart';
import 'package:splend_vpn/data/models/server_node.dart';
import 'package:splend_vpn/vpn_engine/xray_config_builder.dart';

void main() {
  const node = ServerNode(
    tag: 'test-node',
    name: 'Test node',
    address: 'example.com',
    port: 443,
    outbound: {
      'protocol': 'vless',
      'settings': {
        'vnext': [{
          'address': 'example.com',
          'port': 443,
          'users': [{'id': '00000000-0000-0000-0000-000000000001'}],
        }],
      },
    },
  );

  group('XrayConfigBuilder routing', () {
    test('routes Russian GeoIP and GeoSite categories to direct', () {
      final config = XrayConfigBuilder().build(
        node,
        mode: RoutingMode.bypassRussia,
      );
      final routing = config['routing'] as Map<String, dynamic>;
      final rules = routing['rules'] as List<dynamic>;

      expect(rules[0]['ip'], containsAll(['geoip:private', 'geoip:ru']));
      expect(rules[0]['outboundTag'], 'direct');
      expect(rules[1]['domain'], contains('geosite:located-in-ru'));
      expect(rules[1]['outboundTag'], 'direct');
      expect(rules.last['outboundTag'], 'proxy');
      expect(routing['domainStrategy'], 'IPIfNonMatch');
    });

    test('keeps global mode routed through the proxy', () {
      final config = XrayConfigBuilder().build(node);
      final routing = config['routing'] as Map<String, dynamic>;
      final rules = routing['rules'] as List<dynamic>;

      expect(rules, hasLength(1));
      expect(rules.single['outboundTag'], 'proxy');
    });
  });
}
