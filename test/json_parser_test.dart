import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:splend_vpn/data/services/json_parser.dart';

void main() {
  Map<String, dynamic> outbound({String? tag, String? remarks}) => {
        if (tag != null) 'tag': tag,
        if (remarks != null) 'remarks': remarks,
        'protocol': 'vless',
        'settings': {
          'vnext': [
            {
              'address': 'edge.example.net',
              'port': 443,
              'users': [
                {'id': '00000000-0000-4000-8000-000000000001'}
              ],
            }
          ],
        },
      };

  test('extracts a VLESS node from a full Xray config', () {
    final body = jsonEncode({'outbounds': [outbound(tag: 'node-us')]});
    final nodes = SubscriptionJsonParser().parse(body);
    expect(nodes, hasLength(1));
    expect(nodes.single.tag, 'node-us');
    expect(nodes.single.address, 'edge.example.net');
    expect(nodes.single.port, 443);
  });

  test('uses remarks when the outbound has no tag', () {
    final body = jsonEncode({'outbounds': [outbound(remarks: 'Germany')]});
    final nodes = SubscriptionJsonParser().parse(body);
    expect(nodes.single.tag, 'Germany');
    expect(nodes.single.name, 'Germany');
  });

  test('normalizes the flat VLESS settings emitted by 3x-ui', () {
    final body = jsonEncode({
      'outbounds': [
        {
          'protocol': 'vless',
          'tag': 'node-flat',
          'settings': {
            'address': 'edge.example.net',
            'port': 8443,
            'id': '00000000-0000-4000-8000-000000000002',
            'encryption': 'none',
            'flow': 'xtls-rprx-vision',
          },
          'streamSettings': {'network': 'tcp', 'security': 'reality'},
        }
      ],
    });

    final nodes = SubscriptionJsonParser().parse(body);
    expect(nodes, hasLength(1));
    expect(nodes.single.address, 'edge.example.net');
    expect(nodes.single.port, 8443);
    final normalized = nodes.single.outbound['settings'] as Map;
    final vnext = normalized['vnext'] as List;
    final server = vnext.single as Map;
    final user = (server['users'] as List).single as Map;
    expect(user['id'], '00000000-0000-4000-8000-000000000002');
    expect(user['encryption'], 'none');
    expect(user['flow'], 'xtls-rprx-vision');
    expect(nodes.single.outbound['streamSettings'], {
      'network': 'tcp',
      'security': 'reality',
    });
  });

  test('accepts an array of individual Xray configs', () {
    final body = jsonEncode([
      {'outbounds': [outbound(tag: 'node-one')]},
      {'outbounds': [outbound(tag: 'node-two')]},
    ]);
    final nodes = SubscriptionJsonParser().parse(body);
    expect(nodes.map((node) => node.tag), ['node-one', 'node-two']);
  });

  test('rejects JSON without a valid VLESS outbound', () {
    expect(
      () => SubscriptionJsonParser().parse(jsonEncode({'outbounds': []})),
      throwsA(isA<SubscriptionFormatException>()),
    );
  });
}
