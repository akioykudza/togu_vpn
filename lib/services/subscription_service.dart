import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/server.dart';
import '../models/subscription.dart';
import 'subscription_parser.dart';

class FetchedSubscription {
  FetchedSubscription({
    required this.title,
    required this.servers,
    required this.usedBytes,
    required this.totalBytes,
    required this.expiresAt,
  });

  final String? title;
  final List<Server> servers;
  final int usedBytes;
  final int? totalBytes;
  final DateTime? expiresAt;
}

/// Fetches a subscription URL, derives a friendly name from headers and
/// extracts traffic / expiry metadata commonly returned by panels.
class SubscriptionService {
  SubscriptionService({http.Client? client, SubscriptionParser? parser})
      : _client = client ?? http.Client(),
        _parser = parser ?? SubscriptionParser();

  final http.Client _client;
  final SubscriptionParser _parser;

  Future<FetchedSubscription> fetch(String url, {required String id}) async {
    final res = await _client.get(
      Uri.parse(url),
      headers: const {'User-Agent': 'Togu/1.0 (+sing-box)'},
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('HTTP ${res.statusCode}: failed to fetch subscription');
    }

    final headers = res.headers;
    String? title = _decodeHeader(
      headers['profile-title'] ?? headers['subscription-title'],
    );
    if (title == null || title.isEmpty) {
      title = _extractFromBody(res.body);
    }

    final infoHeader = headers['subscription-userinfo'] ?? '';
    final info = _parseUserInfo(infoHeader);

    final parsed = _parser.parse(res.body, id, profileTitle: title);

    return FetchedSubscription(
      title: parsed.profileTitle ?? title,
      servers: parsed.servers,
      usedBytes: (info['upload'] ?? 0) + (info['download'] ?? 0),
      totalBytes: info['total'] == 0 ? null : info['total'],
      expiresAt: info['expire'] != null && info['expire']! > 0
          ? DateTime.fromMillisecondsSinceEpoch(info['expire']! * 1000)
          : null,
    );
  }

  /// Decode RFC 5987 (UTF-8'') style headers and base64-encoded ones.
  String? _decodeHeader(String? raw) {
    if (raw == null) return null;
    final m = RegExp(r"UTF-?8''(.+)$", caseSensitive: false).firstMatch(raw);
    if (m != null) {
      try {
        return Uri.decodeComponent(m.group(1)!);
      } catch (_) {}
    }
    final trimmed = raw.trim();
    if (RegExp(r'^[A-Za-z0-9+/=_-]+$').hasMatch(trimmed) &&
        trimmed.length > 4) {
      try {
        final bytes = base64.decode(
          trimmed + '=' * ((4 - trimmed.length % 4) % 4),
        );
        final decoded = utf8.decode(bytes);
        if (decoded.length < 64 && !decoded.contains('://')) return decoded;
      } catch (_) {}
    }
    return trimmed;
  }

  /// Look for a `# Title` or `// Title` comment at the top of the body.
  String? _extractFromBody(String body) {
    for (final line in body.split('\n').take(3)) {
      final t = line.trim();
      if (t.startsWith('#')) {
        final cleaned = t.replaceFirst(RegExp(r'^[#\s]+'), '').trim();
        if (cleaned.isNotEmpty && cleaned.length < 64) return cleaned;
      }
    }
    return null;
  }

  Map<String, int?> _parseUserInfo(String header) {
    final out = <String, int?>{
      'upload': 0,
      'download': 0,
      'total': 0,
      'expire': 0,
    };
    for (final pair in header.split(';')) {
      final kv = pair.trim().split('=');
      if (kv.length != 2) continue;
      final v = int.tryParse(kv[1].trim());
      if (v == null) continue;
      out[kv[0].trim()] = v;
    }
    return out;
  }

  /// Determines if [s] is due for an automatic refresh based on its interval.
  bool needsRefresh(Subscription s) {
    if (s.lastSyncAt == null) return true;
    final diff = DateTime.now().difference(s.lastSyncAt!);
    return diff.inHours >= s.refreshIntervalHours;
  }
}
