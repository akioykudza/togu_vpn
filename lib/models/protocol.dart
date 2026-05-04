/// Supported outbound protocols. The label is what we render in the UI.
enum VpnProtocol {
  vless('VLESS'),
  vmess('VMess'),
  trojan('Trojan'),
  shadowsocks('Shadowsocks'),
  shadowsocksR('ShadowsocksR'),
  hysteria('Hysteria'),
  hysteria2('Hysteria 2'),
  tuic('TUIC'),
  reality('Reality'),
  wireguard('WireGuard'),
  socks('SOCKS'),
  http('HTTP'),
  xhttp('XHTTP'),
  unknown('—');

  const VpnProtocol(this.label);

  final String label;

  /// Maps to the URI scheme used in subscription links.
  static VpnProtocol fromScheme(String scheme) {
    switch (scheme.toLowerCase()) {
      case 'vless':
        return VpnProtocol.vless;
      case 'vmess':
        return VpnProtocol.vmess;
      case 'trojan':
      case 'trojan-go':
        return VpnProtocol.trojan;
      case 'ss':
        return VpnProtocol.shadowsocks;
      case 'ssr':
        return VpnProtocol.shadowsocksR;
      case 'hysteria':
      case 'hy':
        return VpnProtocol.hysteria;
      case 'hysteria2':
      case 'hy2':
        return VpnProtocol.hysteria2;
      case 'tuic':
        return VpnProtocol.tuic;
      case 'reality':
        return VpnProtocol.reality;
      case 'wireguard':
      case 'wg':
        return VpnProtocol.wireguard;
      case 'socks':
      case 'socks5':
        return VpnProtocol.socks;
      case 'http':
      case 'https':
        return VpnProtocol.http;
      case 'xhttp':
        return VpnProtocol.xhttp;
      default:
        return VpnProtocol.unknown;
    }
  }
}
