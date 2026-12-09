class ServerNode {
  const ServerNode({
    required this.tag, required this.name, required this.address,
    required this.port, required this.outbound, this.countryCode, this.pingMs,
  });
  final String tag;
  final String name;
  final String address;
  final int port;
  final Map<String, dynamic> outbound;
  final String? countryCode;
  final int? pingMs;

  ServerNode copyWith({int? pingMs}) => ServerNode(
    tag: tag, name: name, address: address, port: port,
    outbound: outbound, countryCode: countryCode, pingMs: pingMs ?? this.pingMs,
  );

  Map<String, dynamic> toMap() => {
    'tag': tag, 'name': name, 'address': address, 'port': port,
    'outbound': outbound, 'countryCode': countryCode, 'pingMs': pingMs,
  };

  factory ServerNode.fromMap(Map<String, dynamic> map) => ServerNode(
    tag: map['tag'] as String,
    name: map['name'] as String,
    address: map['address'] as String,
    port: map['port'] as int,
    outbound: Map<String, dynamic>.from(map['outbound'] as Map),
    countryCode: map['countryCode'] as String?,
    pingMs: map['pingMs'] as int?,
  );
}
