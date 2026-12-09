import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:splend_vpn/data/models/subscription.dart';

class StorageService {
  StorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _storage;
  static const _key = 'splendvpn.subscription.v1';
  Future<void> initialize() async {}

  Future<void> saveSubscription(Subscription value) =>
      _storage.write(key: _key, value: jsonEncode(value.toMap()));

  Future<Subscription?> loadSubscription() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return null;
    try {
      final value = jsonDecode(raw);
      return value is Map<String, dynamic> ? Subscription.fromMap(value) : null;
    } on Object { return null; }
  }

  Future<void> deleteSubscription() => _storage.delete(key: _key);
}
