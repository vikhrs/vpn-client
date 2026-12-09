import 'package:shared_preferences/shared_preferences.dart';

enum SplitTunnelMode { all, onlySelected, excludeSelected }

class SplitTunnelSelection {
  const SplitTunnelSelection({required this.mode, required this.packages});
  final SplitTunnelMode mode;
  final Set<String> packages;
}

class SplitTunnelPreferences {
  static const _modeKey = 'splendvpn.split.mode';
  static const _packagesKey = 'splendvpn.split.packages';

  Future<SplitTunnelSelection> load() async {
    final prefs = await SharedPreferences.getInstance();
    final mode = SplitTunnelMode.values.firstWhere(
      (value) => value.name == prefs.getString(_modeKey),
      orElse: () => SplitTunnelMode.all,
    );
    return SplitTunnelSelection(
      mode: mode,
      packages: (prefs.getStringList(_packagesKey) ?? const <String>[]).toSet(),
    );
  }

  Future<void> save(SplitTunnelSelection value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_modeKey, value.mode.name);
    await prefs.setStringList(_packagesKey, value.packages.toList());
  }
}
