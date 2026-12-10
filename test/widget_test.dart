import 'package:flutter_test/flutter_test.dart';
import 'package:splend_vpn/core/utils/url_validator.dart';

void main() {
  const validator = SubscriptionUrlValidator();

  test('accepts the website subscription URL format', () {
    expect(
      validator.isValid('https://splend-vpn.online/sub/demo_123'),
      isTrue,
    );
  });

  test('rejects other domains and unsupported URL forms', () {
    expect(validator.isValid('https://example.com/sub/demo'), isFalse);
    expect(validator.isValid('http://splend-vpn.online/sub/demo'), isFalse);
    expect(validator.isValid('https://splend-vpn.online/spvpn/demo'), isFalse);
    expect(validator.isValid('vless://demo'), isFalse);
  });
}
