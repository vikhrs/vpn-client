import 'package:flutter_test/flutter_test.dart';
import 'package:splend_vpn/core/utils/url_validator.dart';

void main() {
  const validator = SubscriptionUrlValidator();

  test('accepts only the official SplendVPN subscription URL format', () {
    expect(
      validator.isValid('https://splend-vpn.online:2096/spvpn/demo_123'),
      isTrue,
    );
  });

  test('rejects other domains and unsupported URL forms', () {
    expect(validator.isValid('https://example.com:2096/spvpn/demo'), isFalse);
    expect(validator.isValid('http://splend-vpn.online:2096/spvpn/demo'), isFalse);
    expect(validator.isValid('https://splend-vpn.online/spvpn/demo'), isFalse);
    expect(validator.isValid('https://splend-vpn.online/sub/demo'), isFalse);
    expect(validator.isValid('vless://demo'), isFalse);
  });
}
