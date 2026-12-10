import 'package:flutter_test/flutter_test.dart';
import 'package:splend_vpn/core/utils/url_validator.dart';

void main() {
  const validator = SubscriptionUrlValidator();

  test('accepts only the official SplendVPN subscription format', () {
    expect(validator.isValid('https://splend-vpn.online:2096/spvpn/TOKEN'), isTrue);
    expect(validator.isValid('https://splend-vpn.online:2096/spvpn/b8e6d812e46d558497195f7fb8a043f9'), isTrue);
  });

  test('rejects alternate routes, ports and domains', () {
    expect(validator.isValid('https://splend-vpn.online/sub/TOKEN'), isFalse);
    expect(validator.isValid('https://splend-vpn.online:2096/sub/TOKEN'), isFalse);
    expect(validator.isValid('https://splend-vpn.online/spvpn/TOKEN'), isFalse);
    expect(validator.isValid('https://example.com:2096/spvpn/TOKEN'), isFalse);
    expect(validator.isValid('https://splend-vpn.online:2096/other/TOKEN'), isFalse);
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
