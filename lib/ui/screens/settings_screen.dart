import 'package:material_ui/material_ui.dart';
import 'package:splend_vpn/core/theme/app_themes.dart';
import 'package:splend_vpn/core/theme/theme_provider.dart';
import 'package:splend_vpn/ui/screens/split_tunnel_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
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
        ListTile(
          leading: const Icon(Icons.alt_route),
          title: const Text('Раздельное туннелирование'),
          subtitle: const Text('Выбор приложений Android — подготовленный интерфейс'),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SplitTunnelScreen())),
        ),
        const ListTile(
          title: Text('Маршрутизация'),
          subtitle: Text('Rule требует актуальные geoip.dat и geosite.dat.'),
        ),
      ]),
    );
  }
}
