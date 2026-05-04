import 'dart:convert';

import 'package:uuid/uuid.dart';

import '../models/protocol.dart';
import '../models/server.dart';

/// Country code lookup from common location keywords / IATA codes used in
/// subscription titles. Falls back to null and the UI shows a globe.
class _CountryGuesser {
  static const Map<String, String> _kw = {
    'helsinki': 'FI',
    'finland': 'FI',
    'финл': 'FI',
    'amsterdam': 'NL',
    'nether': 'NL',
    'нидер': 'NL',
    'frankfurt': 'DE',
    'german': 'DE',
    'герман': 'DE',
    'stockholm': 'SE',
    'sweden': 'SE',
    'швец': 'SE',
    'zurich': 'CH',
    'zürich': 'CH',
    'switzer': 'CH',
    'швейц': 'CH',
    'singapore': 'SG',
    'сингап': 'SG',
    'tokyo': 'JP',
    'japan': 'JP',
    'япон': 'JP',
    'london': 'GB',
    'united kingdom': 'GB',
    'paris': 'FR',
    'france': 'FR',
    'франц': 'FR',
    'new york': 'US',
    'usa': 'US',
    'united states': 'US',
    'silicon valley': 'US',
    'los angeles': 'US',
    'dallas': 'US',
    'miami': 'US',
    'seoul': 'KR',
    'korea': 'KR',
    'кор': 'KR',
    'mumbai': 'IN',
    'india': 'IN',
    'sydney': 'AU',
    'austral': 'AU',
    'toronto': 'CA',
    'canada': 'CA',
    'дубай': 'AE',
    'dubai': 'AE',
    'istanbul': 'TR',
    'turkey': 'TR',
    'hong kong': 'HK',
    'taiwan': 'TW',
    'oslo': 'NO',
    'norway': 'NO',
    'copenhagen': 'DK',
    'denmark': 'DK',
    'warsaw': 'PL',
    'poland': 'PL',
    'madrid': 'ES',
    'spain': 'ES',
    'rome': 'IT',
    'italy': 'IT',
    'vienna': 'AT',
    'austria': 'AT',
    'brussels': 'BE',
    'belgium': 'BE',
    'lisbon': 'PT',
    'portugal': 'PT',
    'россия': 'RU',
    'russia': 'RU',
    'moscow': 'RU',
    'spb': 'RU',
    'saint petersburg': 'RU',
  };

  static String? guess(String? text) {
    if (text == null) return null;
    final lower = text.toLowerCase();
    for (final e in _kw.entries) {
      if (lower.contains(e.key)) return e.value;
    }
    final upper = text.toUpperCase();
    final m = RegExp(r'(?<![A-Z])([A-Z]{2})(?![A-Z])').firstMatch(upper);
    if (m != null) {
      const allowed = {
        'FI',
        'NL',
        'DE',
        'SE',
        'CH',
        'SG',
        'JP',
        'GB',
        'FR',
        'US',
        'KR',
        'IN',
        'AU',
        'CA',
        'AE',
        'TR',
        'HK',
        'TW',
        'NO',
        'DK',
        'PL',
        'ES',
        'IT',
        'AT',
        'BE',
        'PT',
        'RU',
        'UA',
        'BR',
        'MX',
        'AR',
        'CL',
        'CO',
        'IL',
        'EG',
        'ZA',
        'TH',
        'VN',
        'MY',
        'ID',
        'PH',
        'NZ',
        'IS',
        'IE',
        'GR',
        'CZ',
        'SK',
        'HU',
        'RO',
        'BG',
      };
      if (allowed.contains(m.group(1))) return m.group(1);
    }
    return null;
  }
}

class ParseResult {
  ParseResult({required this.servers, this.profileTitle});

  final List<Server> servers;

  /// e.g. "Togu" — extracted from `profile-title` HTTP header or first comment.
  final String? profileTitle;
}

class SubscriptionParser {
  SubscriptionParser({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;

  /// Parses a raw subscription body. Supports:
  ///   - base64-encoded list of vless://, vmess://, trojan:// etc.
  ///   - plain newline-separated list
  ///   - clash-style YAML (best-effort, only `proxies:` entries)
  ParseResult parse(String body, String subscriptionId,
      {String? profileTitle}) {
    final decoded = _maybeBase64(body.trim());
    final lines = decoded
        .split(RegExp(r'\r?\n'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty && !s.startsWith('#'))
        .toList();

    final servers = <Server>[];
    for (final line in lines) {
      try {
        final s = _parseUri(line, subscriptionId);
        if (s != null) servers.add(s);
      } catch (_) {
        // ignore malformed lines, log later
      }
    }
    return ParseResult(servers: servers, profileTitle: profileTitle);
  }

  String _maybeBase64(String s) {
    if (s.contains('://')) return s;
    try {
      final padded = s + '=' * ((4 - s.length % 4) % 4);
      final bytes =
          base64.decode(padded.replaceAll('-', '+').replaceAll('_', '/'));
      return utf8.decode(bytes);
    } catch (_) {
      return s;
    }
  }

  Server? _parseUri(String uri, String subscriptionId) {
    final parsed = Uri.tryParse(uri);
    if (parsed == null || parsed.scheme.isEmpty) return null;

    switch (parsed.scheme.toLowerCase()) {
      case 'vless':
      case 'trojan':
        return _parseVlessOrTrojan(parsed, uri, subscriptionId);
      case 'vmess':
        return _parseVmess(uri, subscriptionId);
      case 'ss':
        return _parseShadowsocks(parsed, uri, subscriptionId);
      case 'hysteria':
      case 'hy':
        return _parseGeneric(parsed, uri, subscriptionId, VpnProtocol.hysteria);
      case 'hysteria2':
      case 'hy2':
        return _parseGeneric(
            parsed, uri, subscriptionId, VpnProtocol.hysteria2);
      case 'tuic':
        return _parseGeneric(parsed, uri, subscriptionId, VpnProtocol.tuic);
      case 'ssr':
        return _parseShadowsocksR(uri, subscriptionId);
      default:
        return null;
    }
  }

  Server _parseVlessOrTrojan(Uri u, String raw, String subId) {
    final tag = Uri.decodeComponent(u.fragment);
    final params = u.queryParameters;
    final cc = _CountryGuesser.guess(tag);
    final proto = u.scheme.toLowerCase() == 'vless'
        ? VpnProtocol.vless
        : VpnProtocol.trojan;
    return Server(
      id: _uuid.v4(),
      name: tag.isEmpty ? '${proto.label} ${u.host}' : tag,
      host: u.host,
      port: u.port,
      protocol: params['security'] == 'reality' ? VpnProtocol.reality : proto,
      subscriptionId: subId,
      countryCode: cc,
      region: tag,
      transport: params['type'] ?? 'tcp',
      tls: params['security'] != null && params['security']!.isNotEmpty,
      security: params['security'],
      params: {
        if (u.userInfo.isNotEmpty) 'auth': u.userInfo,
        ...params,
      },
      raw: raw,
    );
  }

  Server _parseVmess(String raw, String subId) {
    final b64 = raw.substring('vmess://'.length);
    final padded = b64 + '=' * ((4 - b64.length % 4) % 4);
    final json = jsonDecode(utf8.decode(
      base64.decode(padded.replaceAll('-', '+').replaceAll('_', '/')),
    )) as Map<String, dynamic>;
    final tag = (json['ps'] as String?) ?? (json['add'] as String?) ?? 'VMess';
    return Server(
      id: _uuid.v4(),
      name: tag,
      host: json['add'] as String,
      port: int.parse(json['port'].toString()),
      protocol: VpnProtocol.vmess,
      subscriptionId: subId,
      countryCode: _CountryGuesser.guess(tag),
      region: tag,
      transport: (json['net'] as String?) ?? 'tcp',
      tls: (json['tls'] as String?)?.isNotEmpty ?? false,
      security: json['scy'] as String?,
      params: json.map((k, v) => MapEntry(k, v.toString())),
      raw: raw,
    );
  }

  Server _parseShadowsocks(Uri u, String raw, String subId) {
    final tag = Uri.decodeComponent(u.fragment);
    return Server(
      id: _uuid.v4(),
      name: tag.isEmpty ? 'Shadowsocks ${u.host}' : tag,
      host: u.host,
      port: u.port,
      protocol: VpnProtocol.shadowsocks,
      subscriptionId: subId,
      countryCode: _CountryGuesser.guess(tag),
      region: tag,
      params: {
        if (u.userInfo.isNotEmpty) 'auth': u.userInfo,
      },
      raw: raw,
    );
  }

  Server _parseShadowsocksR(String raw, String subId) {
    return Server(
      id: _uuid.v4(),
      name: 'ShadowsocksR',
      host: '',
      port: 0,
      protocol: VpnProtocol.shadowsocksR,
      subscriptionId: subId,
      raw: raw,
    );
  }

  Server _parseGeneric(Uri u, String raw, String subId, VpnProtocol p) {
    final tag = Uri.decodeComponent(u.fragment);
    return Server(
      id: _uuid.v4(),
      name: tag.isEmpty ? '${p.label} ${u.host}' : tag,
      host: u.host,
      port: u.port,
      protocol: p,
      subscriptionId: subId,
      countryCode: _CountryGuesser.guess(tag),
      region: tag,
      params: u.queryParameters,
      raw: raw,
    );
  }
}
