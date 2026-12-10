import 'package:splend_vpn/core/constants.dart';

class SubscriptionUrlValidator {
  const SubscriptionUrlValidator();
  static final RegExp _id = RegExp(r'^[a-zA-Z0-9_-]+$');

  bool isValid(String input) {
    final uri = Uri.tryParse(input.trim());
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.toLowerCase() != AppConstants.subscriptionHost ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.pathSegments.length != 2) return false;

    final route = uri.pathSegments.first;
    final id = uri.pathSegments[1];
    if (!_id.hasMatch(id)) return false;

    // Current subscriptions use /sub/<id> on HTTPS/443.
    if (route == 'sub') {
      return (uri.port == 443 || uri.port == 0) &&
          uri.path == '/sub/' + id;
    }

    // Existing official subscriptions still use :2096/spvpn/<id>.
    if (route == 'spvpn') {
      return uri.port == AppConstants.subscriptionPort &&
          uri.path == '/spvpn/' + id;
    }

    return false;
  }

  String? validate(String input) =>
      isValid(input) ? null : AppConstants.unsupportedSubscriptionMessage;
}
