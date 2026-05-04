enum LogLevel { info, warn, error, debug }

extension LogLevelX on LogLevel {
  String get label => switch (this) {
        LogLevel.info => 'INFO',
        LogLevel.warn => 'WARN',
        LogLevel.error => 'ERROR',
        LogLevel.debug => 'DEBUG',
      };
}

/// Sources match the "источник" sidebar in the Logs screen.
class LogSource {
  static const core = 'core';
  static const tun = 'tun';
  static const dns = 'dns';
  static const route = 'route';
  static const subscriptions = 'subscriptions';
  static const tls = 'tls';
  static const heartbeat = 'heartbeat';

  static const all = [core, tun, dns, route, subscriptions, tls, heartbeat];
}

class LogEntry {
  LogEntry({
    required this.timestamp,
    required this.level,
    required this.source,
    required this.message,
  });

  final DateTime timestamp;
  final LogLevel level;
  final String source;
  final String message;

  Map<String, dynamic> toJson() => {
        't': timestamp.toIso8601String(),
        'l': level.name,
        's': source,
        'm': message,
      };

  factory LogEntry.fromJson(Map<String, dynamic> j) => LogEntry(
        timestamp: DateTime.parse(j['t'] as String),
        level: LogLevel.values
            .firstWhere((e) => e.name == j['l'], orElse: () => LogLevel.info),
        source: j['s'] as String,
        message: j['m'] as String,
      );
}
