import 'dart:convert';
import 'package:splend_vpn/data/models/server_node.dart';

class SubscriptionFormatException implements Exception {
  const SubscriptionFormatException(this.message);
  final String message;
  @override
  String toString() => message;
}

class SubscriptionJsonParser {
  List<ServerNode> parse(String body) {
    dynamic root;
    try {
      root = jsonDecode(body);
    } on FormatException {
      throw const SubscriptionFormatException('Сервер вернул некорректный JSON.');
    }

    final configs = <Map<String, dynamic>>[];
    void collect(dynamic value) {
      if (value is List) {
        for (final item in value) {
          collect(item);
        }
      } else if (value is Map) {
        final map = Map<String, dynamic>.from(value);
        if (map['outbounds'] is List) {
          configs.add(map);
        } else if (map['protocol'] == 'vless') {
          configs.add({'outbounds': [map]});
        } else {
          for (final key in ['servers', 'nodes', 'configs', 'items']) {
            if (map[key] is List) {
              collect(map[key]);
              break;
            }
          }
        }
      }
    }

    collect(root);
    final nodes = <ServerNode>[];
    final tags = <String>{};
    var generatedTag = 1;

    for (final config in configs) {
      for (final raw in config['outbounds'] as List) {
        if (raw is! Map) continue;
        final out = Map<String, dynamic>.from(raw);
        if (out['protocol'] != 'vless') continue;

        final rawSettings = out['settings'];
        if (rawSettings is! Map) continue;
        final settings = Map<String, dynamic>.from(rawSettings);

        // 3x-ui can emit either classic Xray vnext settings or its flat
        // JSON subscription form (address/port/id directly in settings).
        if (settings['vnext'] is! List) {
          final address = settings['address']?.toString().trim() ?? '';
          final port = int.tryParse(settings['port']?.toString() ?? '');
          final id = settings['id']?.toString().trim() ?? '';
          if (address.isEmpty || port == null || id.isEmpty) continue;

          final user = <String, dynamic>{
            'id': id,
            'encryption': settings['encryption']?.toString() ?? 'none',
          };
          for (final key in ['flow', 'level', 'email']) {
            if (settings.containsKey(key)) user[key] = settings[key];
          }

          final server = <String, dynamic>{
            'address': address,
            'port': port,
            'users': [user],
          };
          for (final key in ['packetEncoding']) {
            if (settings.containsKey(key)) {
              // This is a server-level VLESS option, not a user field.
              server[key] = settings[key];
            }
          }

          settings
            ..remove('address')
            ..remove('port')
            ..remove('id')
            ..remove('encryption')
            ..remove('flow')
            ..remove('level')
            ..remove('email')
            ..['vnext'] = [server];
          out['settings'] = settings;
        }

        final vnext = settings['vnext'];
        if (vnext is! List || vnext.isEmpty || vnext.first is! Map) continue;
        final server = Map<String, dynamic>.from(vnext.first as Map);
        final address = server['address']?.toString().trim() ?? '';
        final port = int.tryParse(server['port']?.toString() ?? '');
        final users = server['users'];
        if (address.isEmpty ||
            port == null ||
            port < 1 ||
            port > 65535 ||
            users is! List ||
            users.isEmpty ||
            users.first is! Map) {
          continue;
        }
        final user = Map<String, dynamic>.from(users.first as Map);
        if ((user['id']?.toString().trim() ?? '').isEmpty) continue;

        final candidateName =
            (out['remarks'] ?? out['name'] ?? out['ps'] ?? '').toString().trim();
        var tag = out['tag']?.toString().trim() ?? '';
        if (tag.isEmpty) {
          tag = candidateName.isNotEmpty
              ? candidateName
              : 'vless-${generatedTag++}';
        }
        if (!tags.add(tag)) continue;
        out['tag'] = tag;
        final label = candidateName.isEmpty ? tag : candidateName;
        nodes.add(ServerNode(
          tag: tag,
          name: label,
          address: address,
          port: port,
          outbound: out,
        ));
      }
    }

    if (nodes.isEmpty) {
      throw const SubscriptionFormatException(
        'В подписке не найдено корректных VLESS-локаций.',
      );
    }
    return nodes;
  }
}
