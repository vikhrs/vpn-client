import 'package:shared_preferences/shared_preferences.dart';

class RoutingModePreferences {
  static const _russiaBypassKey = 'splendvpn.routing.bypass_russia';

  Future<bool> isRussiaBypassEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_russiaBypassKey) ?? false;
  }

  Future<void> setRussiaBypassEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_russiaBypassKey, enabled);
  }
}
