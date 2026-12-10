import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:splend_vpn/core/constants.dart';
import 'package:splend_vpn/core/utils/url_validator.dart';
import 'package:splend_vpn/data/models/subscription.dart';
import 'package:splend_vpn/data/services/api_service.dart';
import 'package:splend_vpn/data/services/storage_service.dart';
import 'package:splend_vpn/ui/screens/qr_scanner_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({required this.storage, required this.onSaved, super.key});
  final StorageService storage;
  final ValueChanged<Subscription> onSaved;
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool _busy = false;
  final _validator = const SubscriptionUrlValidator();

  void _message(String value) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value), duration: const Duration(seconds: 5)),
    );
  }

  Future<void> _showError(String value) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Не удалось добавить подписку'),
        content: SingleChildScrollView(child: SelectableText(value)),
        actions: [TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Закрыть'),
        )],
      ),
    );
  }

  Future<void> _add(String input) async {
    if (!_validator.isValid(input)) {
      _message(AppConstants.unsupportedSubscriptionMessage);
      return;
    }
    setState(() => _busy = true);
    try {
      final subscription = await SubscriptionApiService().fetch(input);
      await widget.storage.saveSubscription(subscription);
      if (!mounted) return;
      widget.onSaved(subscription);
      if (Navigator.of(context).canPop()) Navigator.of(context).pop();
    } on Object catch (error) {
      await _showError(error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _clipboard() async {
    final value = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    if (value == null || value.trim().isEmpty) {
      _message('Буфер обмена пуст.');
      return;
    }
    await _add(value);
  }

  Future<void> _scan() async {
    final value = await Navigator.push<String>(
      context, MaterialPageRoute(builder: (_) => const QrScannerScreen()),
    );
    if (value != null) await _add(value);
  }

  Future<void> _open(String value) async =>
      launchUrl(Uri.parse(value), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('SplendVPN')),
    body: SafeArea(child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: ListView(padding: const EdgeInsets.all(24), children: [
        const SizedBox(height: 28),
        Center(child: CircleAvatar(
          radius: 38,
          backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.14),
          child: Text(
            'S',
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontSize: 48,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
        )),
        const SizedBox(height: 24),
        Text('Добро пожаловать в SplendVPN',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        const Text(
          'Добавьте ссылку на подписку или отсканируйте QR-код. После подключения вы сможете выбрать сервер и настроить соединение.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
          const Text('Получить подписку'),
          TextButton(onPressed: () => _open(AppConstants.websiteUrl), child: const Text('Открыть сайт SplendVPN')),
          TextButton(onPressed: () => _open(AppConstants.telegramBotUrl), child: const Text('Открыть Telegram-бота')),
        ]))),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: _busy ? null : _scan,
          icon: const Icon(Icons.qr_code_scanner), label: const Text('Сканировать QR-код'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _busy ? null : _clipboard,
          icon: const Icon(Icons.content_paste), label: const Text('Вставить ссылку из буфера'),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54)),
        ),
        if (_busy) const Padding(
          padding: EdgeInsets.all(20),
          child: Center(child: CircularProgressIndicator()),
        ),
      ]),
    ))),
  );
}
