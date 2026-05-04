import 'dart:io';

import 'package:http/http.dart' as http;

class IpInfo {
  IpInfo({this.local, this.public, this.country, this.fetchedAt});

  final String? local;
  final String? public;
  final String? country;
  final DateTime? fetchedAt;
}

class IpService {
  IpService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<String?> localIpV4() async {
    try {
      final ifs = await NetworkInterface.list(
        includeLinkLocal: false,
        includeLoopback: false,
        type: InternetAddressType.IPv4,
      );
      for (final iface in ifs) {
        for (final addr in iface.addresses) {
          if (!addr.isLoopback && addr.address.startsWith(RegExp(r'\d'))) {
            return addr.address;
          }
        }
      }
    } catch (_) {}
    return null;
  }

  Future<IpInfo> publicIp() async {
    const endpoints = [
      'https://ipapi.co/json',
      'https://ipinfo.io/json',
      'https://api.ipify.org?format=json',
    ];
    for (final e in endpoints) {
      try {
        final res =
            await _client.get(Uri.parse(e)).timeout(const Duration(seconds: 5));
        if (res.statusCode == 200) {
          final body = res.body;
          final ipMatch = RegExp(r'"ip"\s*:\s*"([^"]+)"').firstMatch(body);
          final countryMatch = RegExp(r'"country(?:_code)?"\s*:\s*"([A-Z]{2})"')
              .firstMatch(body);
          if (ipMatch != null) {
            return IpInfo(
              public: ipMatch.group(1),
              country: countryMatch?.group(1),
              fetchedAt: DateTime.now(),
            );
          }
        }
      } catch (_) {
        continue;
      }
    }
    return IpInfo(fetchedAt: DateTime.now());
  }
}
