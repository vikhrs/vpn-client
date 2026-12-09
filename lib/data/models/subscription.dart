class Subscription {
  const Subscription({
    required this.url, required this.nodes, this.title = 'SplendVPN',
    this.uploadBytes = 0, this.downloadBytes = 0, this.totalBytes = 0,
    this.expiresAt, this.updateIntervalHours, this.updatedAt,
  });
  final String url;
  final String title;
  final List<dynamic> nodes;
  final int uploadBytes;
  final int downloadBytes;
  final int totalBytes;
  final DateTime? expiresAt;
  final int? updateIntervalHours;
  final DateTime? updatedAt;
  int get usedBytes => uploadBytes + downloadBytes;
  int get remainingBytes => totalBytes > usedBytes ? totalBytes - usedBytes : 0;

  factory Subscription.fromMap(Map<String, dynamic> map) => Subscription(
    url: map['url'] as String,
    title: map['title'] as String? ?? 'SplendVPN',
    nodes: map['nodes'] as List<dynamic>? ?? const [],
    uploadBytes: map['uploadBytes'] as int? ?? 0,
    downloadBytes: map['downloadBytes'] as int? ?? 0,
    totalBytes: map['totalBytes'] as int? ?? 0,
    expiresAt: map['expiresAt'] == null ? null : DateTime.tryParse(map['expiresAt'] as String),
    updateIntervalHours: map['updateIntervalHours'] as int?,
    updatedAt: map['updatedAt'] == null ? null : DateTime.tryParse(map['updatedAt'] as String),
  );

  Map<String, dynamic> toMap() => {
    'url': url, 'title': title, 'nodes': nodes,
    'uploadBytes': uploadBytes, 'downloadBytes': downloadBytes,
    'totalBytes': totalBytes, 'expiresAt': expiresAt?.toIso8601String(),
    'updateIntervalHours': updateIntervalHours,
    'updatedAt': updatedAt?.toIso8601String(),
  };
}
