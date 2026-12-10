import 'dart:convert';
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:splend_vpn/core/constants.dart';
import 'package:splend_vpn/core/utils/url_validator.dart';
import 'package:splend_vpn/data/models/subscription.dart';
import 'package:splend_vpn/data/services/json_parser.dart';

class SubscriptionApiService {
  SubscriptionApiService({
    http.Client? client,
    FlutterSecureStorage? secureStorage,
    Future<String> Function()? hwidProvider,
  })  : _client = client ?? http.Client(),
        _secureStorage = secureStorage ?? const FlutterSecureStorage(),
        _hwidProvider = hwidProvider;
  final http.Client _client;
  final FlutterSecureStorage _secureStorage;
  final Future<String> Function()? _hwidProvider;
  static const String _hwidStorageKey = 'splendvpn.device.hwid.v1';

  Future<String> _getOrCreateHwid() async {
    if (_hwidProvider != null) return _hwidProvider();
    final stored = await _secureStorage.read(key: _hwidStorageKey);
    if (stored != null && stored.isNotEmpty) return stored;

    final random = Random.secure();
    final hwid = List<String>.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    await _secureStorage.write(key: _hwidStorageKey, value: hwid);
    return hwid;
  }
  final _validator = const SubscriptionUrlValidator();
  final _parser = SubscriptionJsonParser();
  static const int _maxResponseBytes = 5 * 1024 * 1024;

  Future<Subscription> fetch(String url) async {
    if (!_validator.isValid(url)) {
      throw const FormatException(AppConstants.unsupportedSubscriptionMessage);
    }
    try {
      final hwid = await _getOrCreateHwid();
      final request = http.Request('GET', Uri.parse(url.trim()))
        ..headers['X-HWID'] = hwid
        ..headers['X-Device-OS'] = _deviceOs
        ..headers['Accept'] = 'application/json, text/plain;q=0.9, */*;q=0.8'
        ..headers['User-Agent'] = 'SplendVPN/1.0.1'
        ..followRedirects = false;
      final streamed = await _client.send(request).timeout(AppConstants.requestTimeout);

      if (streamed.statusCode >= 300 && streamed.statusCode < 400) {
        throw FormatException(
          'Сервер подписки вернул HTTP ${streamed.statusCode} (перенаправление). '
          'Проверьте адрес подписки.',
        );
      }
      if (streamed.statusCode != 200) {
        final errorBytes = await streamed.stream.take(1).fold<List<int>>(
          <int>[],
          (buffer, chunk) {
            buffer.addAll(chunk.take(512));
            return buffer;
          },
        );
        final responseText = utf8.decode(errorBytes, allowMalformed: true)
            .replaceAll(RegExp(r'\s+'), ' ').trim();
        final detail = responseText.isEmpty
            ? ''
            : ': ' + responseText.substring(0, responseText.length > 180 ? 180 : responseText.length);
        throw FormatException(
          'Ошибка сервера подписки: HTTP ${streamed.statusCode} '
          '${streamed.reasonPhrase ?? ''}$detail',
        );
      }
      final declaredLength = streamed.contentLength;
      if (declaredLength != null && declaredLength > _maxResponseBytes) {
        throw const FormatException('Ответ подписки превышает допустимый размер.');
      }
      final bytes = await streamed.stream.fold<List<int>>(
        <int>[],
        (buffer, chunk) {
          if (buffer.length + chunk.length > _maxResponseBytes) {
            throw const FormatException('Ответ подписки превышает допустимый размер.');
          }
          buffer.addAll(chunk);
          return buffer;
        },
      );
      final body = utf8.decode(bytes, allowMalformed: false);
      final nodes = _parser.parse(body);
      final headers = streamed.headers;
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
    } finally {
      _client.close();
    }
  }

  static String get _deviceOs {
    // Keep the HWID header mandatory on every supported platform.
    return 'unknown';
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
