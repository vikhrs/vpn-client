import 'dart:async';
import 'package:flutter/material.dart';
import 'package:splend_vpn/data/models/server_node.dart';
import 'package:splend_vpn/data/models/subscription.dart';
import 'package:splend_vpn/data/services/api_service.dart';
import 'package:splend_vpn/data/services/routing_settings.dart';
import 'package:splend_vpn/data/services/split_tunnel_settings.dart';
import 'package:splend_vpn/data/services/storage_service.dart';
import 'package:splend_vpn/ui/screens/onboarding_screen.dart';
import 'package:splend_vpn/ui/screens/settings_screen.dart';
import 'package:splend_vpn/ui/widgets/connect_button.dart';
import 'package:splend_vpn/ui/widgets/server_tile.dart';
import 'package:splend_vpn/ui/widgets/subscription_card.dart';
import 'package:splend_vpn/vpn_engine/ping_service.dart';
import 'package:splend_vpn/vpn_engine/vpn_channel.dart';
import 'package:splend_vpn/vpn_engine/xray_config_builder.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.subscription, required this.storage,
    required this.onSubscriptionChanged, required this.onDeleteSubscription, super.key,
  });
  final Subscription subscription;
  final StorageService storage;
  final ValueChanged<Subscription> onSubscriptionChanged;
  final Future<void> Function() onDeleteSubscription;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _vpn = VpnChannel();
  final _builder = XrayConfigBuilder();
  final _routingPreferences = RoutingModePreferences();
  late List<ServerNode> _nodes;
  ServerNode? _selected;
  bool _busy = false;
  bool _connected = false;
  DateTime? _started;
  Timer? _timer;
  Duration _elapsed = Duration.zero;
  RoutingMode _mode = RoutingMode.global;

  @override
  void initState() {
    super.initState();
    _nodes = widget.subscription.nodes.whereType<Map>()
        .map((e) => ServerNode.fromMap(Map<String, dynamic>.from(e))).toList();
    _selected = _nodes.isEmpty ? null : _nodes.first;
    _loadRoutingMode();
    _refresh(silent: true);
  }

  Future<void> _loadRoutingMode() async {
    final enabled = await _routingPreferences.isRussiaBypassEnabled();
    if (mounted) {
      setState(() => _mode = enabled ? RoutingMode.bypassRussia : RoutingMode.global);
    }
  }

  Future<void> _setRoutingMode(RoutingMode mode) async {
    setState(() => _mode = mode);
    try {
      await _routingPreferences.setRussiaBypassEnabled(mode == RoutingMode.bypassRussia);
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Не удалось сохранить маршрутизацию: $error')),
        );
      }
    }
  }

  Future<void> _openSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
    await _loadRoutingMode();
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  Future<void> _refresh({bool silent = false}) async {
    try {
      final value = await SubscriptionApiService().fetch(widget.subscription.url);
      await widget.storage.saveSubscription(value);
      if (!mounted) return;
      setState(() {
        _nodes = value.nodes.whereType<Map>()
            .map((e) => ServerNode.fromMap(Map<String, dynamic>.from(e))).toList();
        _selected ??= _nodes.isEmpty ? null : _nodes.first;
      });
      widget.onSubscriptionChanged(value);
    } on Object catch (error) {
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Обновление: $error')));
      }
    }
  }

  Future<void> _toggle() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (_connected) {
        await _vpn.stop();
        _timer?.cancel();
        setState(() { _connected = false; _started = null; _elapsed = Duration.zero; });
      } else {
        final node = _selected;
        if (node == null) throw StateError('Нет доступных серверов.');
        final split = await SplitTunnelPreferences().load();
        await _vpn.start(
          _builder.encode(node, mode: _mode),
          splitMode: split.mode.name,
          splitPackages: split.packages.toList(),
        );
        if (!mounted) return;
        setState(() { _connected = true; _started = DateTime.now(); });
        _timer = Timer.periodic(const Duration(seconds: 1), (_) {
          if (mounted && _started != null) {
            setState(() => _elapsed = DateTime.now().difference(_started!));
          }
        });
      }
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('VPN: $error')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _autoSelect() async {
    if (_connected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Отключите VPN для замера задержки серверов.')),
      );
      return;
    }
    final best = await PingService().best(_nodes);
    if (best != null && mounted) setState(() => _selected = best);
  }

  String get _clock =>
      '${_elapsed.inHours.toString().padLeft(2, '0')}:'
      '${(_elapsed.inMinutes % 60).toString().padLeft(2, '0')}:'
      '${(_elapsed.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('SplendVPN'), actions: [
      PopupMenuButton<String>(
        onSelected: (value) async {
          if (value == 'settings') await _openSettings();
          if (value == 'refresh') await _refresh();
          if (value == 'replace') {
            await Navigator.push(context, MaterialPageRoute(builder: (_) =>
              OnboardingScreen(storage: widget.storage, onSaved: widget.onSubscriptionChanged)));
          }
          if (value == 'delete') await widget.onDeleteSubscription();
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'settings', child: ListTile(
            contentPadding: EdgeInsets.zero, leading: Icon(Icons.tune), title: Text('Настройки'),
          )),
          PopupMenuItem(value: 'refresh', child: Text('Обновить подписку')),
          PopupMenuItem(value: 'replace', child: Text('Заменить подписку')),
          PopupMenuItem(value: 'delete', child: Text('Удалить подписку')),
        ],
      ),
    ]),
    body: SafeArea(child: ListView(padding: const EdgeInsets.all(18), children: [
      ConnectButton(connected: _connected, busy: _busy, elapsed: _clock, onPressed: _toggle),
      const SizedBox(height: 20),
      SubscriptionCard(subscription: widget.subscription),
      const SizedBox(height: 20),
      Row(children: [
        Expanded(child: Text('Локации', style: Theme.of(context).textTheme.titleLarge)),
        TextButton.icon(onPressed: _autoSelect, icon: const Icon(Icons.bolt), label: const Text('Автовыбор')),
      ]),
      SegmentedButton<RoutingMode>(
        segments: const [
          ButtonSegment(value: RoutingMode.global, label: Text('Global')),
          ButtonSegment(value: RoutingMode.bypassRussia, label: Text('Россия напрямую')),
        ],
        selected: {_mode},
        onSelectionChanged: (value) => _setRoutingMode(value.first),
      ),
      const SizedBox(height: 6),
      Text(
        _mode == RoutingMode.bypassRussia
            ? 'Российские сайты и IP-адреса идут напрямую, остальной трафик — через VPN.'
            : 'Весь трафик направляется через VPN.',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      const SizedBox(height: 12),
      for (final node in _nodes) ServerTile(
        node: node, selected: node.tag == _selected?.tag,
        onTap: () => setState(() => _selected = node),
        onPing: () async {
          if (_connected) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Отключите VPN для замера задержки.')),
            );
            return;
          }
          final result = await PingService().measure(node);
          if (mounted) setState(() {
            _nodes = _nodes.map((e) => e.tag == result.tag ? result : e).toList();
          });
        },
      ),
    ])),
  );
}
