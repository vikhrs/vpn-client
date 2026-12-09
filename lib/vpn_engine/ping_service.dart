import 'package:http/http.dart' as http;
import 'package:splend_vpn/core/constants.dart';
import 'package:splend_vpn/data/models/server_node.dart';

class PingService {
  Future<ServerNode> measure(ServerNode node) async {
    final client = http.Client();
    final watch = Stopwatch()..start();
    try {
      final response = await client.head(Uri.parse(AppConstants.latencyTestUrl))
          .timeout(const Duration(seconds: 5));
      watch.stop();
      if (response.statusCode >= 200 && response.statusCode < 500) {
        return node.copyWith(pingMs: watch.elapsedMilliseconds);
      }
    } on Object {
      // Unreachable probes are marked with a high latency.
    } finally {
      client.close();
    }
    return node.copyWith(pingMs: 10000);
  }

  Future<ServerNode?> best(List<ServerNode> nodes) async {
    if (nodes.isEmpty) return null;
    final results = await Future.wait(nodes.map(measure));
    results.sort((a, b) => (a.pingMs ?? 10000).compareTo(b.pingMs ?? 10000));
    return results.first;
  }
}
