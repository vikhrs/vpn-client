import 'package:material_ui/material_ui.dart';
import 'package:splend_vpn/data/models/server_node.dart';

class ServerTile extends StatelessWidget {
  const ServerTile({required this.node, required this.selected, required this.onTap, required this.onPing, super.key});
  final ServerNode node;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onPing;
  @override
  Widget build(BuildContext context) => Card(child: ListTile(
    onTap: onTap,
    leading: Icon(Icons.public, color: selected ? Theme.of(context).colorScheme.primary : null),
    title: Text(node.name, maxLines: 1, overflow: TextOverflow.ellipsis),
    subtitle: Text(node.address + ':' + node.port.toString()),
    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
      Text(node.pingMs == null ? '—' : node.pingMs.toString() + ' ms'),
      IconButton(onPressed: onPing, icon: const Icon(Icons.refresh)),
      if (selected) const Icon(Icons.check_circle),
    ]),
  ));
}
