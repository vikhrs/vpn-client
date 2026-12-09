import 'package:flutter_test/flutter_test.dart';
import 'package:splend_vpn/core/utils/url_validator.dart';

void main() {
  const validator = SubscriptionUrlValidator();
  test('allows official URL with user ID', () {
    expect(validator.isValid('https://splend-vpn.online:2096/spvpn/aB_123-x'), isTrue);
  });
  test('rejects foreign domain and wrong port', () {
    expect(validator.isValid('https://example.com:2096/spvpn/id'), isFalse);
    expect(validator.isValid('https://splend-vpn.online/spvpn/id'), isFalse);
  });
  test('rejects empty ID, query and fragment', () {
    expect(validator.isValid('https://splend-vpn.online:2096/spvpn/'), isFalse);
    expect(validator.isValid('https://splend-vpn.online:2096/spvpn/id?x=1'), isFalse);
    expect(validator.isValid('https://splend-vpn.online:2096/spvpn/id#x'), isFalse);
  });
  test('rejects userinfo and http', () {
    expect(validator.isValid('https://user@splend-vpn.online:2096/spvpn/id'), isFalse);
    expect(validator.isValid('http://splend-vpn.online:2096/spvpn/id'), isFalse);
  });
}
