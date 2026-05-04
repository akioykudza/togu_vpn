import 'package:flutter_test/flutter_test.dart';
import 'package:togu_vpn/models/protocol.dart';
import 'package:togu_vpn/services/subscription_parser.dart';

void main() {
  test('parses base64-encoded subscription with mixed schemes', () {
    const body =
        'vless://uuid@example.com:443?type=tcp&security=tls#FI · Helsinki\n'
        'trojan://pass@srv.example.org:8443?security=tls&sni=t.example#JP · Tokyo\n'
        'ss://YWVzLTI1Ni1nY206UEFTU1dPUkQ=@1.2.3.4:8388#NL Amsterdam';

    final result = SubscriptionParser().parse(body, 'sub-1');

    expect(result.servers.length, 3);
    expect(result.servers[0].protocol, VpnProtocol.vless);
    expect(result.servers[0].countryCode, 'FI');
    expect(result.servers[1].protocol, VpnProtocol.trojan);
    expect(result.servers[2].protocol, VpnProtocol.shadowsocks);
    expect(result.servers[2].countryCode, 'NL');
  });
}
