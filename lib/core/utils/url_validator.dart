import 'package:splend_vpn/core/constants.dart';

class SubscriptionUrlValidator {
  const SubscriptionUrlValidator();
  static final RegExp _id = RegExp(r'^[a-zA-Z0-9_-]+$');

  bool isValid(String input) {
    final uri = Uri.tryParse(input.trim());
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.toLowerCase() != AppConstants.subscriptionHost ||
        uri.port != AppConstants.subscriptionPort ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.pathSegments.length != 2 ||
        uri.pathSegments.first != 'spvpn') return false;

    final id = uri.pathSegments[1];
    return _id.hasMatch(id) && uri.path == '/spvpn/' + id;
  }

  String? validate(String input) =>
      isValid(input) ? null : AppConstants.unsupportedSubscriptionMessage;
}
