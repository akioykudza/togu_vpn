import 'protocol.dart';

/// Single outbound server / node.
class Server {
  Server({
    required this.id,
    required this.name,
    required this.host,
    required this.port,
    required this.protocol,
    required this.subscriptionId,
    this.region,
    this.countryCode,
    this.tag,
    this.transport = 'tcp',
    this.tls = false,
    this.security,
    this.params = const {},
    this.lastPingMs,
    this.loadPercent,
    this.lastUsedAt,
    this.raw,
  });

  final String id;
  final String name;
  final String host;
  final int port;
  final VpnProtocol protocol;
  final String subscriptionId;

  /// Display region, e.g. "Финляндия · Hetzner FSN1".
  final String? region;

  /// 2-letter ISO 3166-1 alpha-2 code used to render the flag.
  final String? countryCode;

  /// Provider/datacenter tag.
  final String? tag;

  final String transport;
  final bool tls;
  final String? security;

  /// Protocol-specific extras (uuid, password, sni, alpn, etc.). Stored verbatim.
  final Map<String, String> params;

  final int? lastPingMs;
  final double? loadPercent;
  final DateTime? lastUsedAt;

  /// Original subscription URI, kept for debug / re-import.
  final String? raw;

  Server copyWith({
    int? lastPingMs,
    double? loadPercent,
    DateTime? lastUsedAt,
  }) =>
      Server(
        id: id,
        name: name,
        host: host,
        port: port,
        protocol: protocol,
        subscriptionId: subscriptionId,
        region: region,
        countryCode: countryCode,
        tag: tag,
        transport: transport,
        tls: tls,
        security: security,
        params: params,
        lastPingMs: lastPingMs ?? this.lastPingMs,
        loadPercent: loadPercent ?? this.loadPercent,
        lastUsedAt: lastUsedAt ?? this.lastUsedAt,
        raw: raw,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'host': host,
        'port': port,
        'protocol': protocol.name,
        'subscriptionId': subscriptionId,
        'region': region,
        'countryCode': countryCode,
        'tag': tag,
        'transport': transport,
        'tls': tls,
        'security': security,
        'params': params,
        'lastPingMs': lastPingMs,
        'loadPercent': loadPercent,
        'lastUsedAt': lastUsedAt?.toIso8601String(),
        'raw': raw,
      };

  factory Server.fromJson(Map<String, dynamic> j) => Server(
        id: j['id'] as String,
        name: j['name'] as String,
        host: j['host'] as String,
        port: (j['port'] as num).toInt(),
        protocol: VpnProtocol.values.firstWhere((p) => p.name == j['protocol'],
            orElse: () => VpnProtocol.unknown),
        subscriptionId: j['subscriptionId'] as String? ?? '',
        region: j['region'] as String?,
        countryCode: j['countryCode'] as String?,
        tag: j['tag'] as String?,
        transport: j['transport'] as String? ?? 'tcp',
        tls: j['tls'] as bool? ?? false,
        security: j['security'] as String?,
        params: (j['params'] as Map?)
                ?.map((k, v) => MapEntry(k.toString(), v.toString())) ??
            {},
        lastPingMs: j['lastPingMs'] as int?,
        loadPercent: (j['loadPercent'] as num?)?.toDouble(),
        lastUsedAt: j['lastUsedAt'] != null
            ? DateTime.tryParse(j['lastUsedAt'] as String)
            : null,
        raw: j['raw'] as String?,
      );
}
