/// A user-imported subscription URL or static key.
enum SubscriptionStatus { active, expired, error, unknown }

class Subscription {
  Subscription({
    required this.id,
    required this.name,
    required this.url,
    required this.addedAt,
    this.plan,
    this.serverCount = 0,
    this.usedBytes = 0,
    this.totalBytes,
    this.expiresAt,
    this.lastSyncAt,
    this.autoRenew = false,
    this.refreshIntervalHours = 24,
    this.status = SubscriptionStatus.unknown,
    this.iconKind = SubscriptionIcon.star,
  });

  final String id;
  final String name;
  final String url;
  final DateTime addedAt;
  final String? plan;
  final int serverCount;
  final int usedBytes;

  /// null means unlimited (∞).
  final int? totalBytes;
  final DateTime? expiresAt;
  final DateTime? lastSyncAt;
  final bool autoRenew;
  final int refreshIntervalHours;
  final SubscriptionStatus status;
  final SubscriptionIcon iconKind;

  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);

  double get usageFraction {
    if (totalBytes == null || totalBytes == 0) return 0;
    return (usedBytes / totalBytes!).clamp(0.0, 1.0).toDouble();
  }

  Subscription copyWith({
    String? name,
    String? url,
    String? plan,
    int? serverCount,
    int? usedBytes,
    int? totalBytes,
    DateTime? expiresAt,
    DateTime? lastSyncAt,
    bool? autoRenew,
    int? refreshIntervalHours,
    SubscriptionStatus? status,
    SubscriptionIcon? iconKind,
  }) =>
      Subscription(
        id: id,
        name: name ?? this.name,
        url: url ?? this.url,
        addedAt: addedAt,
        plan: plan ?? this.plan,
        serverCount: serverCount ?? this.serverCount,
        usedBytes: usedBytes ?? this.usedBytes,
        totalBytes: totalBytes ?? this.totalBytes,
        expiresAt: expiresAt ?? this.expiresAt,
        lastSyncAt: lastSyncAt ?? this.lastSyncAt,
        autoRenew: autoRenew ?? this.autoRenew,
        refreshIntervalHours: refreshIntervalHours ?? this.refreshIntervalHours,
        status: status ?? this.status,
        iconKind: iconKind ?? this.iconKind,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'url': url,
        'addedAt': addedAt.toIso8601String(),
        'plan': plan,
        'serverCount': serverCount,
        'usedBytes': usedBytes,
        'totalBytes': totalBytes,
        'expiresAt': expiresAt?.toIso8601String(),
        'lastSyncAt': lastSyncAt?.toIso8601String(),
        'autoRenew': autoRenew,
        'refreshIntervalHours': refreshIntervalHours,
        'status': status.name,
        'iconKind': iconKind.name,
      };

  factory Subscription.fromJson(Map<String, dynamic> j) => Subscription(
        id: j['id'] as String,
        name: j['name'] as String,
        url: j['url'] as String,
        addedAt:
            DateTime.tryParse(j['addedAt'] as String? ?? '') ?? DateTime.now(),
        plan: j['plan'] as String?,
        serverCount: (j['serverCount'] as num?)?.toInt() ?? 0,
        usedBytes: (j['usedBytes'] as num?)?.toInt() ?? 0,
        totalBytes: (j['totalBytes'] as num?)?.toInt(),
        expiresAt: j['expiresAt'] != null
            ? DateTime.tryParse(j['expiresAt'] as String)
            : null,
        lastSyncAt: j['lastSyncAt'] != null
            ? DateTime.tryParse(j['lastSyncAt'] as String)
            : null,
        autoRenew: j['autoRenew'] as bool? ?? false,
        refreshIntervalHours:
            (j['refreshIntervalHours'] as num?)?.toInt() ?? 24,
        status: SubscriptionStatus.values.firstWhere(
            (s) => s.name == j['status'],
            orElse: () => SubscriptionStatus.unknown),
        iconKind: SubscriptionIcon.values.firstWhere(
            (s) => s.name == j['iconKind'],
            orElse: () => SubscriptionIcon.star),
      );
}

enum SubscriptionIcon { star, shield, globe, layers, bolt }
