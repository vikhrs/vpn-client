import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:splend_vpn/core/constants.dart';
import 'package:splend_vpn/core/utils/url_validator.dart';
import 'package:splend_vpn/data/models/subscription.dart';
import 'package:splend_vpn/data/services/json_parser.dart';

class SubscriptionApiService {
  SubscriptionApiService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  final _validator = const SubscriptionUrlValidator();
  final _parser = SubscriptionJsonParser();

  Future<Subscription> fetch(String url) async {
    if (!_validator.isValid(url)) {
      throw const FormatException(AppConstants.unsupportedSubscriptionMessage);
    }
    final response = await _client.get(
      Uri.parse(url.trim()), headers: const {'Accept': 'application/json'},
    ).timeout(AppConstants.requestTimeout);
    if (response.statusCode != 200) {
      throw Exception('Ошибка сервера подписки: HTTP ' + response.statusCode.toString());
    }
    final body = utf8.decode(response.bodyBytes, allowMalformed: false);
    final nodes = _parser.parse(body);
    final headers = response.headers;
    final info = _parseInfo(headers['subscription-userinfo'] ?? '');
    final expires = info['expire'];
    final title = headers['profile-title']?.trim();
    return Subscription(
      url: url.trim(),
      title: title == null || title.isEmpty ? 'SplendVPN' : title,
      nodes: nodes.map((node) => node.toMap()).toList(),
      uploadBytes: info['upload'] ?? 0,
      downloadBytes: info['download'] ?? 0,
      totalBytes: info['total'] ?? 0,
      expiresAt: expires == null || expires == 0
          ? null : DateTime.fromMillisecondsSinceEpoch(expires * 1000),
      updateIntervalHours: int.tryParse(headers['profile-update-interval'] ?? ''),
      updatedAt: DateTime.now(),
    );
  }

  Map<String, int> _parseInfo(String value) {
    final result = <String, int>{};
    for (final item in value.split(';')) {
      final pair = item.trim().split('=');
      if (pair.length != 2) continue;
      final number = int.tryParse(pair[1].trim());
      if (number != null) result[pair[0].trim().toLowerCase()] = number;
    }
    return result;
  }

  void close() => _client.close();
}
