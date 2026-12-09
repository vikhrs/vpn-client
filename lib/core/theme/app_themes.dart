import 'package:material_ui/material_ui.dart';

enum AppTheme {
  dark('Темная', Color(0xFF111318), Color(0xFF8B9CFF), Brightness.dark),
  light('Белая', Color(0xFFF4F6FA), Color(0xFF4057C8), Brightness.light),
  emerald('Изумрудная', Color(0xFF101A18), Color(0xFF39D6A0), Brightness.dark),
  ocean('Океанская', Color(0xFF0D1726), Color(0xFF54B7FF), Brightness.dark),
  purple('Фиолетовая', Color(0xFF191326), Color(0xFFB88CFF), Brightness.dark),
  orange('Оранжевая', Color(0xFF1D1712), Color(0xFFFFB45C), Brightness.dark),
  cyan('Бирюзовая', Color(0xFF101B20), Color(0xFF55DDE0), Brightness.dark),
  crimson('Малиновая', Color(0xFF1D121A), Color(0xFFFF6B9B), Brightness.dark);
  const AppTheme(this.label, this.background, this.accent, this.brightness);
  final String label;
  final Color background;
  final Color accent;
  final Brightness brightness;
}

ThemeData buildTheme(AppTheme theme) {
  final scheme = ColorScheme.fromSeed(
    seedColor: theme.accent,
    brightness: theme.brightness,
    surface: theme.brightness == Brightness.dark
        ? const Color(0xFF1A1E26) : Colors.white,
  ).copyWith(primary: theme.accent, secondary: theme.accent);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: theme.background,
    cardTheme: CardThemeData(
      color: scheme.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}
