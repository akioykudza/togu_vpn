import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/server.dart';
import '../models/protocol.dart';
import '../models/settings.dart';

/// Translates Togu's [Server] model into a sing-box config and manages the
/// lifecycle of the sing-box process.
///
/// MVP: this assumes a `sing-box` binary is shipped next to the app
/// executable (or available on PATH). When the binary is missing the service
/// stays in "stub" mode and the rest of the app behaves as if disconnected.
class SingBoxService {
  Process? _process;
  StreamSubscription? _stdoutSub;
  StreamSubscription? _stderrSub;
  final _logCtrl = StreamController<String>.broadcast();

  Stream<String> get logs => _logCtrl.stream;

  bool get isRunning => _process != null;

  /// Where the running config and TUN socket live.
  Future<Directory> _runtimeDir() async {
    final base = await getApplicationSupportDirectory();
    final d = Directory('${base.path}/sing-box-runtime');
    if (!d.existsSync()) d.createSync(recursive: true);
    return d;
  }

  /// Resolve the sing-box binary path. Prefers the bundled copy next to the
  /// app exe; falls back to `sing-box` on PATH for development.
  Future<String?> _resolveBinary() async {
    final exe = Platform.resolvedExecutable;
    final exeDir = Directory(exe).parent;
    final candidate = Platform.isWindows
        ? '${exeDir.path}\\sing-box.exe'
        : '${exeDir.path}/sing-box';
    if (File(candidate).existsSync()) return candidate;
    final which = Platform.isWindows ? 'where' : 'which';
    try {
      final res = await Process.run(which, ['sing-box']);
      if (res.exitCode == 0) {
        return (res.stdout as String).split('\n').first.trim();
      }
    } catch (_) {}
    return null;
  }

  Map<String, dynamic> buildConfig({
    required Server server,
    required AppSettings settings,
  }) {
    final outbound = _buildOutbound(server);
    final inbounds = <Map<String, dynamic>>[];
    if (settings.tunMode) {
      inbounds.add({
        'type': 'tun',
        'tag': 'tun-in',
        'interface_name': 'togu0',
        'address': ['198.18.0.1/15'],
        'mtu': settings.mtu,
        'auto_route': true,
        'strict_route': true,
        'stack': 'system',
        'sniff': true,
      });
    }
    inbounds.add({
      'type': 'mixed',
      'tag': 'mixed-in',
      'listen': '127.0.0.1',
      'listen_port': 2080,
    });

    final dnsServers = <Map<String, dynamic>>[
      {
        'tag': 'cloudflare',
        'address': 'https://1.1.1.1/dns-query',
      },
      {
        'tag': 'system',
        'address': 'local',
        'detour': 'direct',
      },
    ];

    final route = {
      'rules': <Map<String, dynamic>>[
        {
          'inbound': ['mixed-in'],
          if (settings.bypassLocal) 'ip_is_private': true,
          'outbound': 'direct',
        },
        if (settings.bypassRu)
          {
            'rule_set': 'geosite-ru',
            'outbound': 'direct',
          },
      ],
      'auto_detect_interface': true,
      'final': 'proxy',
    };

    return {
      'log': {
        'level': 'info',
        'timestamp': true,
      },
      'dns': {
        'servers': dnsServers,
        'final': 'cloudflare',
        'strategy': 'prefer_ipv4',
        if (settings.dnsLeakProtection) 'independent_cache': true,
      },
      'inbounds': inbounds,
      'outbounds': [
        outbound,
        {'type': 'direct', 'tag': 'direct'},
        {'type': 'block', 'tag': 'block'},
      ],
      'route': route,
      'experimental': {
        'cache_file': {
          'enabled': true,
          'path': 'cache.db',
        },
      },
    };
  }

  Map<String, dynamic> _buildOutbound(Server s) {
    final base = <String, dynamic>{
      'tag': 'proxy',
      'server': s.host,
      'server_port': s.port,
    };

    final tls = s.tls
        ? <String, dynamic>{
            'enabled': true,
            'server_name': s.params['sni'] ?? s.params['host'] ?? s.host,
            if (s.params['alpn'] != null) 'alpn': s.params['alpn']!.split(','),
            if (s.params['fp'] != null)
              'utls': {'enabled': true, 'fingerprint': s.params['fp']},
          }
        : null;

    switch (s.protocol) {
      case VpnProtocol.vless:
      case VpnProtocol.reality:
        return {
          ...base,
          'type': 'vless',
          'uuid': s.params['auth'] ?? s.params['id'] ?? '',
          if (s.params['flow'] != null) 'flow': s.params['flow'],
          if (tls != null) 'tls': tls,
          if (s.params['security'] == 'reality')
            'tls': {
              'enabled': true,
              'server_name': s.params['sni'] ?? s.host,
              'reality': {
                'enabled': true,
                'public_key': s.params['pbk'] ?? '',
                if (s.params['sid'] != null) 'short_id': s.params['sid'],
              },
              'utls': {
                'enabled': true,
                'fingerprint': s.params['fp'] ?? 'chrome',
              },
            },
        };
      case VpnProtocol.vmess:
        return {
          ...base,
          'type': 'vmess',
          'uuid': s.params['id'] ?? s.params['auth'] ?? '',
          'security': s.params['scy'] ?? 'auto',
          if (tls != null) 'tls': tls,
        };
      case VpnProtocol.trojan:
        return {
          ...base,
          'type': 'trojan',
          'password': s.params['auth'] ?? '',
          if (tls != null) 'tls': tls,
        };
      case VpnProtocol.shadowsocks:
        final auth = s.params['auth'] ?? '';
        String method = '';
        String password = '';
        if (auth.contains(':')) {
          final parts = auth.split(':');
          method = parts.first;
          password = parts.sublist(1).join(':');
        } else {
          try {
            final decoded = utf8.decode(base64.decode(
              auth + '=' * ((4 - auth.length % 4) % 4),
            ));
            final parts = decoded.split(':');
            method = parts.first;
            password = parts.sublist(1).join(':');
          } catch (_) {
            password = auth;
          }
        }
        return {
          ...base,
          'type': 'shadowsocks',
          'method': method,
          'password': password,
        };
      case VpnProtocol.hysteria:
        return {
          ...base,
          'type': 'hysteria',
          if (s.params['auth'] != null) 'auth_str': s.params['auth'],
          if (tls != null) 'tls': {...tls, 'enabled': true},
        };
      case VpnProtocol.hysteria2:
        return {
          ...base,
          'type': 'hysteria2',
          if (s.params['auth'] != null) 'password': s.params['auth'],
          if (tls != null) 'tls': {...tls, 'enabled': true},
        };
      case VpnProtocol.tuic:
        return {
          ...base,
          'type': 'tuic',
          if (s.params['uuid'] != null) 'uuid': s.params['uuid'],
          if (s.params['password'] != null) 'password': s.params['password'],
          'congestion_control': s.params['cc'] ?? 'bbr',
          if (tls != null) 'tls': {...tls, 'enabled': true},
        };
      case VpnProtocol.wireguard:
        return {
          ...base,
          'type': 'wireguard',
          'private_key': s.params['private_key'] ?? '',
          'peer_public_key': s.params['peer_public_key'] ?? '',
          'local_address': (s.params['local_address'] ?? '').split(','),
        };
      default:
        return {
          ...base,
          'type': 'direct',
        };
    }
  }

  Future<bool> start({
    required Server server,
    required AppSettings settings,
  }) async {
    await stop();
    final binary = await _resolveBinary();
    if (binary == null) {
      _logCtrl
          .add('[stub] sing-box binary not found — running in UI demo mode');
      return false;
    }
    final dir = await _runtimeDir();
    final cfgFile = File('${dir.path}/config.json');
    final cfg = buildConfig(server: server, settings: settings);
    await cfgFile
        .writeAsString(const JsonEncoder.withIndent('  ').convert(cfg));

    _process = await Process.start(
      binary,
      ['run', '-c', cfgFile.path],
      workingDirectory: dir.path,
      runInShell: false,
    );

    _stdoutSub = _process!.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen(_logCtrl.add);
    _stderrSub = _process!.stderr
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen(_logCtrl.add);

    return true;
  }

  Future<void> stop() async {
    if (_process != null) {
      _process!.kill();
      try {
        await _process!.exitCode.timeout(const Duration(seconds: 2));
      } catch (_) {}
      _process = null;
    }
    await _stdoutSub?.cancel();
    await _stderrSub?.cancel();
    _stdoutSub = null;
    _stderrSub = null;
  }

  Future<void> dispose() async {
    await stop();
    await _logCtrl.close();
  }
}
