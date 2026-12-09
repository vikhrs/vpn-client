import 'package:material_ui/material_ui.dart';
import 'package:splend_vpn/data/models/subscription.dart';

class SubscriptionCard extends StatelessWidget {
  const SubscriptionCard({required this.subscription, super.key});
  final Subscription subscription;
  String _size(int bytes) {
    if (bytes <= 0) return '—';
    const units = ['Б', 'КБ', 'МБ', 'ГБ', 'ТБ'];
    var value = bytes.toDouble();
    var i = 0;
    while (value >= 1024 && i < units.length - 1) { value /= 1024; i++; }
    return value.toStringAsFixed(1) + ' ' + units[i];
  }
  @override
  Widget build(BuildContext context) {
    final expires = subscription.expiresAt == null ? 'Не указана'
      : MaterialLocalizations.of(context).formatShortDate(subscription.expiresAt!);
    return Card(child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(subscription.title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        Text('Остаток трафика: ' + _size(subscription.remainingBytes)),
        Text('Использовано: ' + _size(subscription.usedBytes)),
        Text('Окончание: ' + expires),
      ]),
    ));
  }
}
