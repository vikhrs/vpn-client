import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:splend_vpn/core/theme/theme_provider.dart';
import 'package:splend_vpn/data/services/storage_service.dart';
import 'package:splend_vpn/ui/screens/app_root.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ThemeProvider.instance.initialize();
  runApp(SplendVpnApp(storage: StorageService()));
  WidgetsBinding.instance.addPostFrameCallback((_) {
    Permission.notification.request();
  });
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
      theme: ThemeProvider.instance.themeData,
      home: AppRoot(storage: storage),
    ),
  );
}
