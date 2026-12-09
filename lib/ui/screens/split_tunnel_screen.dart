import 'package:material_ui/material_ui.dart';
import 'package:splend_vpn/data/services/split_tunnel_settings.dart';
import 'package:splend_vpn/vpn_engine/vpn_channel.dart';

class SplitTunnelScreen extends StatefulWidget {
  const SplitTunnelScreen({super.key});
  @override
  State<SplitTunnelScreen> createState() => _SplitTunnelScreenState();
}

class _SplitTunnelScreenState extends State<SplitTunnelScreen> {
  final _vpn = VpnChannel();
  final _preferences = SplitTunnelPreferences();
  List<Map<String, dynamic>> _apps = [];
  final Set<String> _selected = {};
  SplitTunnelMode _mode = SplitTunnelMode.all;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        _vpn.getInstalledApps(),
        _preferences.load(),
      ]);
      _apps = results[0] as List<Map<String, dynamic>>;
      final saved = results[1] as SplitTunnelSelection;
      _selected.addAll(saved.packages);
      _mode = saved.mode;
    } on Object {
      // The OS may restrict app enumeration on some versions.
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    if (_mode == SplitTunnelMode.onlySelected && _selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Выберите хотя бы одно приложение.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await _preferences.save(SplitTunnelSelection(mode: _mode, packages: _selected));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Настройки раздельного туннелирования сохранены.')),
        );
        Navigator.pop(context);
      }
    } on Object catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Раздельное туннелирование')),
    body: _loading
      ? const Center(child: CircularProgressIndicator())
      : Column(children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: DropdownButtonFormField<SplitTunnelMode>(
              initialValue: _mode,
              decoration: const InputDecoration(labelText: 'Режим'),
              items: const [
                DropdownMenuItem(value: SplitTunnelMode.all, child: Text('Все приложения через VPN')),
                DropdownMenuItem(value: SplitTunnelMode.onlySelected, child: Text('Только выбранные через VPN')),
                DropdownMenuItem(value: SplitTunnelMode.excludeSelected, child: Text('Выбранные напрямую')),
              ],
              onChanged: (value) { if (value != null) setState(() => _mode = value); },
            ),
          ),
          Expanded(
            child: _apps.isEmpty
              ? const Center(child: Text('Список приложений недоступен.'))
              : ListView(children: [
                  for (final app in _apps)
                    CheckboxListTile(
                      value: _selected.contains(app['packageName']),
                      title: Text(app['label']?.toString() ?? 'Приложение'),
                      subtitle: Text(app['packageName']?.toString() ?? ''),
                      onChanged: (value) => setState(() {
                        final id = app['packageName']?.toString() ?? '';
                        if (value == true) { _selected.add(id); } else { _selected.remove(id); }
                      }),
                    ),
                ]),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Сохранение…' : 'Сохранить'),
              ),
            ),
          ),
        ]),
  );
}
