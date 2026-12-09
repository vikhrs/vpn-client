import 'package:material_ui/material_ui.dart';

class ConnectButton extends StatelessWidget {
  const ConnectButton({required this.connected, required this.busy, required this.elapsed, required this.onPressed, super.key});
  final bool connected;
  final bool busy;
  final String elapsed;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Column(children: [
      const SizedBox(height: 18),
      AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        width: 204, height: 204,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: accent.withValues(alpha: connected ? .20 : .08),
          border: Border.all(color: accent, width: connected ? 5 : 2),
          boxShadow: [BoxShadow(color: accent.withValues(alpha: .18), blurRadius: 28)],
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: busy ? null : onPressed,
          child: Center(child: busy ? const CircularProgressIndicator()
            : Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(connected ? Icons.power_settings_new : Icons.shield_outlined, size: 48, color: accent),
                const SizedBox(height: 8),
                Text(connected ? 'Отключить' : 'Подключить',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              ])),
        ),
      ),
      const SizedBox(height: 12),
      Text(connected ? elapsed : 'Готов к подключению'),
    ]);
  }
}
