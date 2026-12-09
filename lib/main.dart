import 'package:material_ui/material_ui.dart';
import 'package:splend_vpn/core/theme/theme_provider.dart';
import 'package:splend_vpn/data/services/storage_service.dart';
import 'package:splend_vpn/ui/screens/app_root.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ThemeProvider.instance.initialize();
  runApp(SplendVpnApp(storage: StorageService()));
}

class SplendVpnApp extends StatelessWidget {
  const SplendVpnApp({required this.storage, super.key});
  final StorageService storage;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: ThemeProvider.instance,
    builder: (context, _) => MaterialApp(
      title: 'SplendVPN',
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        // ignore: deprecated_member_use
        return MaterialUiCompatibilityBridge(child: child ?? const SizedBox.shrink());
      },
      theme: ThemeProvider.instance.themeData,
      home: AppRoot(storage: storage),
    ),
  );
}
