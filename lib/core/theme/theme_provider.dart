import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:splend_vpn/core/theme/app_themes.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider._();
  static final ThemeProvider instance = ThemeProvider._();
  AppTheme _theme = AppTheme.dark;
  AppTheme get theme => _theme;
  ThemeData get themeData => buildTheme(_theme);

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _theme = AppTheme.values.firstWhere(
      (value) => value.name == prefs.getString('app_theme'),
      orElse: () => AppTheme.dark,
    );
  }

  Future<void> setTheme(AppTheme value) async {
    _theme = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_theme', value.name);
  }
}
