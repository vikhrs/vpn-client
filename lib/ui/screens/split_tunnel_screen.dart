import 'package:flutter/material.dart';
import 'package:splend_vpn/vpn_engine/vpn_channel.dart';

class SplitTunnelScreen extends StatefulWidget {
  const SplitTunnelScreen({super.key});
  @override
  State<SplitTunnelScreen> createState() => _SplitTunnelScreenState();
}

class _SplitTunnelScreenState extends State<SplitTunnelScreen> {
  final _vpn = VpnChannel();
  List<Map<String, dynamic>> _apps = [];
  final Set<String> _selected = {};
  bool _loading = true;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    try { _apps = await _vpn.getInstalledApps(); } on Object { /* unsupported */ }
    if (mounted) setState(() => _loading = false);
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Раздельное туннелирование')),
    body: _loading ? const Center(child: CircularProgressIndicator())
      : _apps.isEmpty ? const Center(child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Получение списка приложений ещё не реализовано для этой платформы.'),
        ))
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
  );
}
