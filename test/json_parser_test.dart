import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:splend_vpn/data/services/json_parser.dart';

void main() {
  Map<String, dynamic> outbound({String? tag, String? remarks}) => {
    if (tag != null) 'tag': tag,
    if (remarks != null) 'remarks': remarks,
    'protocol': 'vless',
    'settings': {
      'vnext': [{
        'address': 'edge.example.net',
        'port': 443,
        'users': [{'id': '00000000-0000-4000-8000-000000000001'}],
      }],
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

  test('rejects JSON without a valid VLESS outbound', () {
    expect(
      () => SubscriptionJsonParser().parse(jsonEncode({'outbounds': []})),
      throwsA(isA<SubscriptionFormatException>()),
    );
  });
}
