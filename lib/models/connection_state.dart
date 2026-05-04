import 'server.dart';

enum VpnConnectionStatus { disconnected, connecting, connected, error }

class TrafficSample {
  TrafficSample({
    required this.t,
    required this.upBps,
    required this.downBps,
  });

  final DateTime t;

  /// Bytes per second.
  final double upBps;
  final double downBps;
}

class VpnSessionState {
  VpnSessionState({
    this.status = VpnConnectionStatus.disconnected,
    this.server,
    this.startedAt,
    this.pingMs,
    this.uploadBps = 0,
    this.downloadBps = 0,
    this.totalUp = 0,
    this.totalDown = 0,
    this.history = const [],
    this.errorMessage,
  });

  final VpnConnectionStatus status;
  final Server? server;
  final DateTime? startedAt;
  final int? pingMs;
  final double uploadBps;
  final double downloadBps;
  final int totalUp;
  final int totalDown;
  final List<TrafficSample> history;
  final String? errorMessage;

  Duration get elapsed =>
      startedAt == null ? Duration.zero : DateTime.now().difference(startedAt!);

  VpnSessionState copyWith({
    VpnConnectionStatus? status,
    Server? server,
    DateTime? startedAt,
    int? pingMs,
    double? uploadBps,
    double? downloadBps,
    int? totalUp,
    int? totalDown,
    List<TrafficSample>? history,
    String? errorMessage,
    bool clearServer = false,
    bool clearError = false,
  }) =>
      VpnSessionState(
        status: status ?? this.status,
        server: clearServer ? null : (server ?? this.server),
        startedAt: startedAt ?? this.startedAt,
        pingMs: pingMs ?? this.pingMs,
        uploadBps: uploadBps ?? this.uploadBps,
        downloadBps: downloadBps ?? this.downloadBps,
        totalUp: totalUp ?? this.totalUp,
        totalDown: totalDown ?? this.totalDown,
        history: history ?? this.history,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );
}
