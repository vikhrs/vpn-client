import 'package:material_ui/material_ui.dart';
import 'package:splend_vpn/data/models/subscription.dart';
import 'package:splend_vpn/data/services/storage_service.dart';
import 'package:splend_vpn/ui/screens/home_screen.dart';
import 'package:splend_vpn/ui/screens/onboarding_screen.dart';

class AppRoot extends StatefulWidget {
  const AppRoot({required this.storage, super.key});
  final StorageService storage;
  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  Subscription? _subscription;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    widget.storage.loadSubscription().then((value) {
      if (mounted) setState(() { _subscription = value; _loading = false; });
    });
  }

  void _saved(Subscription value) => setState(() => _subscription = value);
  Future<void> _deleted() async {
    await widget.storage.deleteSubscription();
    if (mounted) setState(() => _subscription = null);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final value = _subscription;
    return value == null
        ? OnboardingScreen(storage: widget.storage, onSaved: _saved)
        : HomeScreen(
            subscription: value, storage: widget.storage,
            onSubscriptionChanged: _saved, onDeleteSubscription: _deleted,
          );
  }
}
