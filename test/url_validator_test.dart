import 'package:flutter_test/flutter_test.dart';
import 'package:splend_vpn/core/utils/url_validator.dart';

void main() {
  const validator = SubscriptionUrlValidator();

  test('allows current official SplendVPN subscription URLs', () {
    expect(validator.isValid('https://splend-vpn.online/sub/aB_123-x'), isTrue);
    expect(validator.isValid('https://splend-vpn.online:443/sub/aB_123-x'), isTrue);
  });

  test('allows existing official legacy subscription URLs', () {
    expect(
      validator.isValid('https://splend-vpn.online:2096/spvpn/b8e6d812e46d558497195f7fb8a043f9'),
      isTrue,
    );
  });

  test('rejects foreign domains and unsupported routes', () {
    expect(validator.isValid('https://example.com/sub/id'), isFalse);
    expect(validator.isValid('https://splend-vpn.online/spvpn/id'), isFalse);
    expect(validator.isValid('https://splend-vpn.online:2096/sub/id'), isFalse);
    expect(validator.isValid('https://splend-vpn.online:2096/other/id'), isFalse);
  });

  test('rejects empty ID, query and fragment', () {
    expect(validator.isValid('https://splend-vpn.online/sub/'), isFalse);
    expect(validator.isValid('https://splend-vpn.online/sub/id?x=1'), isFalse);
    expect(validator.isValid('https://splend-vpn.online/sub/id#x'), isFalse);
  });

  test('rejects userinfo and http', () {
    expect(validator.isValid('https://user@splend-vpn.online/sub/id'), isFalse);
    expect(validator.isValid('http://splend-vpn.online/sub/id'), isFalse);
  });
}
