import 'package:flutter/material.dart';
import 'package:splend_vpn/core/theme/app_themes.dart';
import 'package:splend_vpn/core/theme/theme_provider.dart';
import 'package:splend_vpn/data/services/routing_settings.dart';
import 'package:splend_vpn/ui/screens/split_tunnel_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _routingPreferences = RoutingModePreferences();
  bool _bypassRussia = false;
  bool _routingLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadRoutingPreference();
  }

  Future<void> _loadRoutingPreference() async {
    final enabled = await _routingPreferences.isRussiaBypassEnabled();
    if (!mounted) return;
    setState(() {
      _bypassRussia = enabled;
      _routingLoaded = true;
    });
  }

  Future<void> _setRussiaBypass(bool enabled) async {
    setState(() => _bypassRussia = enabled);
    try {
      await _routingPreferences.setRussiaBypassEnabled(enabled);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _bypassRussia = !enabled);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не удалось сохранить настройку: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = ThemeProvider.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Text('Оформление', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        for (final theme in AppTheme.values)
          Card(child: ListTile(
            leading: CircleAvatar(backgroundColor: theme.accent),
            title: Text(theme.label),
            trailing: provider.theme == theme ? const Icon(Icons.check_circle) : null,
            onTap: () => provider.setTheme(theme),
          )),
        const SizedBox(height: 12),
        Text('Маршрутизация', style: Theme.of(context).textTheme.titleLarge),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.public),
          title: const Text('Российские приложения и сайты — напрямую'),
          subtitle: const Text(
            'Российские домены и IP-адреса будут идти мимо VPN. '
            'Остальной трафик останется в VPN. Применяется при следующем подключении.',
          ),
          value: _bypassRussia,
          onChanged: _routingLoaded ? _setRussiaBypass : null,
        ),
        const SizedBox(height: 8),
        ListTile(
          leading: const Icon(Icons.alt_route),
          title: const Text('Раздельное туннелирование'),
          subtitle: const Text('Выбор приложений Android'),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SplitTunnelScreen()),
          ),
        ),
      ]),
    );
  }
}
