import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/connection_state.dart';
import '../models/log_entry.dart';
import '../models/server.dart';
import '../models/settings.dart';
import '../models/subscription.dart';
import '../services/ip_service.dart';
import '../services/ping_service.dart';
import '../services/sing_box_service.dart';
import '../services/storage.dart';
import '../services/subscription_service.dart';

const _uuid = Uuid();

// ============================================================
// Storage
// ============================================================
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (_) => throw UnimplementedError('Override before runApp'),
);

final storageProvider = Provider<AppStorage>((ref) {
  return AppStorage(ref.watch(sharedPreferencesProvider));
});

// ============================================================
// Settings
// ============================================================
class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final storage = ref.watch(storageProvider);
    final raw = storage.getJson<Map<String, dynamic>>('settings');
    if (raw != null) {
      try {
        return AppSettings.fromJson(raw);
      } catch (_) {}
    }
    return AppSettings();
  }

  void update(AppSettings Function(AppSettings) mut) {
    state = mut(state);
    _persist();
  }

  void reset() {
    state = AppSettings();
    _persist();
  }

  Future<void> _persist() async {
    await ref.read(storageProvider).setJson('settings', state.toJson());
  }
}

final settingsProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

// ============================================================
// Logs (in-memory ring buffer + persisted last 1000)
// ============================================================
class LogsController extends Notifier<List<LogEntry>> {
  static const _max = 2000;

  @override
  List<LogEntry> build() {
    final storage = ref.watch(storageProvider);
    final raw = storage.getJson<List<dynamic>>('logs');
    if (raw != null) {
      try {
        return raw.cast<Map<String, dynamic>>().map(LogEntry.fromJson).toList();
      } catch (_) {}
    }
    return _seedLogs();
  }

  void add(LogEntry e) {
    state = [...state, e].length > _max
        ? [...state, e].sublist([...state, e].length - _max)
        : [...state, e];
    _persist();
  }

  void info(String source, String msg) => add(LogEntry(
      timestamp: DateTime.now(),
      level: LogLevel.info,
      source: source,
      message: msg));
  void warn(String source, String msg) => add(LogEntry(
      timestamp: DateTime.now(),
      level: LogLevel.warn,
      source: source,
      message: msg));
  void err(String source, String msg) => add(LogEntry(
      timestamp: DateTime.now(),
      level: LogLevel.error,
      source: source,
      message: msg));
  void debug(String source, String msg) => add(LogEntry(
      timestamp: DateTime.now(),
      level: LogLevel.debug,
      source: source,
      message: msg));

  void clear() {
    state = [];
    _persist();
  }

  Future<void> _persist() async {
    await ref.read(storageProvider).setJson(
          'logs',
          state.map((e) => e.toJson()).toList(),
        );
  }

  /// Demo seed entries so the Logs screen looks realistic on first run.
  List<LogEntry> _seedLogs() {
    final now = DateTime.now();
    DateTime t(int sec) => now.subtract(Duration(seconds: sec));
    return [
      LogEntry(
          timestamp: t(150),
          level: LogLevel.info,
          source: 'core',
          message: 'sing-box service initialized · v1.0'),
      LogEntry(
          timestamp: t(140),
          level: LogLevel.info,
          source: 'subscriptions',
          message: 'sync ok · loaded 0 nodes from 0 sources'),
      LogEntry(
          timestamp: t(120),
          level: LogLevel.debug,
          source: 'route',
          message: 'route table prepared · default → direct'),
    ];
  }
}

final logsProvider =
    NotifierProvider<LogsController, List<LogEntry>>(LogsController.new);

// ============================================================
// Subscriptions
// ============================================================
class SubscriptionsController extends Notifier<List<Subscription>> {
  late SubscriptionService _service;
  Timer? _autoRefreshTimer;

  @override
  List<Subscription> build() {
    _service = SubscriptionService();
    final storage = ref.watch(storageProvider);
    final raw = storage.getJson<List<dynamic>>('subscriptions');
    final list = raw == null
        ? <Subscription>[]
        : raw.cast<Map<String, dynamic>>().map(Subscription.fromJson).toList();

    _autoRefreshTimer ??=
        Timer.periodic(const Duration(minutes: 30), (_) => _maybeAutoRefresh());

    ref.onDispose(() {
      _autoRefreshTimer?.cancel();
    });

    return list;
  }

  Future<Subscription?> add({
    required String url,
    String? customName,
  }) async {
    final id = _uuid.v4();
    final placeholder = Subscription(
      id: id,
      name: customName?.trim().isNotEmpty == true
          ? customName!.trim()
          : 'Загрузка…',
      url: url,
      addedAt: DateTime.now(),
    );
    state = [...state, placeholder];
    _persist();
    return refresh(id);
  }

  Future<Subscription?> refresh(String id) async {
    final idx = state.indexWhere((s) => s.id == id);
    if (idx < 0) return null;
    final cur = state[idx];
    final logs = ref.read(logsProvider.notifier);
    try {
      final fetched = await _service.fetch(cur.url, id: id);
      final updated = cur.copyWith(
        name:
            cur.name == 'Загрузка…' ? (fetched.title ?? 'Подписка') : cur.name,
        plan: cur.plan ?? 'Standard',
        serverCount: fetched.servers.length,
        usedBytes: fetched.usedBytes,
        totalBytes: fetched.totalBytes,
        expiresAt: fetched.expiresAt,
        lastSyncAt: DateTime.now(),
        status: SubscriptionStatus.active,
      );
      _replace(updated);
      ref
          .read(serversProvider.notifier)
          .replaceForSubscription(id, fetched.servers);
      logs.info('subscriptions',
          'sync ok · ${fetched.servers.length} nodes loaded from ${updated.name}');
      return updated;
    } catch (e) {
      final updated = cur.copyWith(status: SubscriptionStatus.error);
      _replace(updated);
      logs.err('subscriptions', 'failed to fetch ${cur.url}: $e');
      return updated;
    }
  }

  Future<void> refreshAll() async {
    for (final s in state) {
      await refresh(s.id);
    }
  }

  void rename(String id, String name) {
    final idx = state.indexWhere((s) => s.id == id);
    if (idx < 0) return;
    _replace(state[idx].copyWith(name: name));
  }

  void setRefreshInterval(String id, int hours) {
    final idx = state.indexWhere((s) => s.id == id);
    if (idx < 0) return;
    _replace(state[idx].copyWith(refreshIntervalHours: hours));
  }

  void remove(String id) {
    state = state.where((s) => s.id != id).toList();
    ref.read(serversProvider.notifier).replaceForSubscription(id, const []);
    _persist();
  }

  void _replace(Subscription s) {
    state = [
      for (final cur in state)
        if (cur.id == s.id) s else cur,
    ];
    _persist();
  }

  Future<void> _maybeAutoRefresh() async {
    for (final s in state) {
      if (_service.needsRefresh(s)) {
        await refresh(s.id);
      }
    }
  }

  Future<void> _persist() async {
    await ref.read(storageProvider).setJson(
          'subscriptions',
          state.map((s) => s.toJson()).toList(),
        );
  }
}

final subscriptionsProvider =
    NotifierProvider<SubscriptionsController, List<Subscription>>(
  SubscriptionsController.new,
);

// ============================================================
// Servers
// ============================================================
class ServersController extends Notifier<List<Server>> {
  @override
  List<Server> build() {
    final raw = ref.watch(storageProvider).getJson<List<dynamic>>('servers');
    if (raw != null) {
      try {
        return raw.cast<Map<String, dynamic>>().map(Server.fromJson).toList();
      } catch (_) {}
    }
    return [];
  }

  void replaceForSubscription(String subId, List<Server> next) {
    final remaining = state.where((s) => s.subscriptionId != subId);
    state = [...remaining, ...next];
    _persist();
  }

  void touchUsed(String id) {
    state = [
      for (final s in state)
        s.id == id ? s.copyWith(lastUsedAt: DateTime.now()) : s,
    ];
    _persist();
  }

  void updatePing(String id, int? ms) {
    state = [
      for (final s in state) s.id == id ? s.copyWith(lastPingMs: ms) : s,
    ];
    _persist();
  }

  void updateLoad(String id, double pct) {
    state = [
      for (final s in state) s.id == id ? s.copyWith(loadPercent: pct) : s,
    ];
    _persist();
  }

  Future<void> _persist() async {
    await ref.read(storageProvider).setJson(
          'servers',
          state.map((s) => s.toJson()).toList(),
        );
  }
}

final serversProvider =
    NotifierProvider<ServersController, List<Server>>(ServersController.new);

/// 5 most-recently-used servers, falls back to the first 5 from any subscription.
final recentServersProvider = Provider<List<Server>>((ref) {
  final all = ref.watch(serversProvider);
  final used = all.where((s) => s.lastUsedAt != null).toList()
    ..sort((a, b) => b.lastUsedAt!.compareTo(a.lastUsedAt!));
  if (used.length >= 5) return used.take(5).toList();
  final fillers = all.where((s) => s.lastUsedAt == null).take(5 - used.length);
  return [...used, ...fillers].take(5).toList();
});

// ============================================================
// Connection state + traffic simulator
// ============================================================
class ConnectionController extends Notifier<VpnSessionState> {
  Timer? _ticker;
  final SingBoxService _singBox = SingBoxService();
  final Random _rng = Random();

  @override
  VpnSessionState build() {
    ref.onDispose(() {
      _ticker?.cancel();
      _singBox.dispose();
    });
    return VpnSessionState();
  }

  Future<void> connect(Server s) async {
    state = state.copyWith(
      status: VpnConnectionStatus.connecting,
      server: s,
      clearError: true,
    );
    final logs = ref.read(logsProvider.notifier);
    logs.info(
        'core', 'connecting to ${s.host}:${s.port} via ${s.protocol.label}');

    final started = await _singBox.start(
      server: s,
      settings: ref.read(settingsProvider),
    );
    if (!started) {
      logs.warn('core', 'sing-box not bundled — running in UI demo mode');
    } else {
      logs.info('core', 'handshake established with ${s.host}:${s.port}');
    }

    state = state.copyWith(
      status: VpnConnectionStatus.connected,
      startedAt: DateTime.now(),
      pingMs: s.lastPingMs ?? 38,
      history: const [],
      totalUp: 0,
      totalDown: 0,
    );
    ref.read(serversProvider.notifier).touchUsed(s.id);
    _startTicker();
  }

  Future<void> disconnect() async {
    _ticker?.cancel();
    _ticker = null;
    await _singBox.stop();
    ref.read(logsProvider.notifier).info('core', 'connection closed');
    state = VpnSessionState();
  }

  Future<void> switchTo(Server s) async {
    await disconnect();
    await connect(s);
  }

  void _startTicker() {
    _ticker?.cancel();
    final base = state.server?.lastPingMs ?? 38;
    _ticker = Timer.periodic(const Duration(seconds: 2), (_) {
      final cur = state;
      if (cur.status != VpnConnectionStatus.connected) return;
      final up = (1.5 + _rng.nextDouble() * 4) * 1024 * 1024 / 8;
      final down = (8 + _rng.nextDouble() * 16) * 1024 * 1024 / 8;
      final history = [
        ...cur.history,
        TrafficSample(t: DateTime.now(), upBps: up, downBps: down),
      ];
      final trimmed =
          history.length > 60 ? history.sublist(history.length - 60) : history;
      state = cur.copyWith(
        uploadBps: up,
        downloadBps: down,
        history: trimmed,
        totalUp: cur.totalUp + (up * 2).round(),
        totalDown: cur.totalDown + (down * 2).round(),
        pingMs: max(15, base + _rng.nextInt(8) - 4),
      );
    });
  }
}

final connectionProvider =
    NotifierProvider<ConnectionController, VpnSessionState>(
        ConnectionController.new);

// ============================================================
// IP Info (poll every 30s)
// ============================================================
final ipInfoProvider = StreamProvider<IpInfo>((ref) async* {
  final svc = IpService();
  while (true) {
    final local = await svc.localIpV4();
    final pub = await svc.publicIp();
    yield IpInfo(
      local: local,
      public: pub.public,
      country: pub.country,
      fetchedAt: DateTime.now(),
    );
    await Future.delayed(const Duration(seconds: 30));
  }
});

// ============================================================
// Ping orchestrator (manual + interval)
// ============================================================
final pingServiceProvider = Provider<PingService>((_) => PingService());

class PingController extends Notifier<bool> {
  @override
  bool build() => false;

  Future<void> pingAll() async {
    if (state) return;
    state = true;
    final svc = ref.read(pingServiceProvider);
    final servers = ref.read(serversProvider);
    final notifier = ref.read(serversProvider.notifier);
    final logs = ref.read(logsProvider.notifier);
    logs.info('core', 'ping check started for ${servers.length} nodes');
    await for (final entry in svc.pingMany(servers
        .where((s) => s.host.isNotEmpty)
        .map((s) => (id: s.id, host: s.host, port: s.port)))) {
      notifier.updatePing(entry.key, entry.value);
    }
    logs.info('core', 'ping check finished');
    state = false;
  }
}

final pingControllerProvider =
    NotifierProvider<PingController, bool>(PingController.new);
