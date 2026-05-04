import '../app/theme/app_theme.dart';
import 'home_widget.dart';

enum AppLanguage { ru, en, system }

class AppSettings {
  AppSettings({
    this.accentId = 'cyan',
    this.brightness = AppBrightness.dark,
    this.density = UiDensity.standard,
    this.language = AppLanguage.ru,
    this.autoStart = false,
    this.startMinimized = false,
    this.minimizeToTray = true,
    this.killSwitch = true,
    this.dnsLeakProtection = true,
    this.ipv6Block = true,
    this.tunMode = true,
    this.bypassLocal = true,
    this.bypassChina = false,
    this.bypassRu = true,
    this.autoConnectOnStart = false,
    this.notifyOnDrop = true,
    this.notifyOnAttack = true,
    this.checkUpdates = true,
    this.telemetryOptOut = true,
    this.experimental = false,
    this.preferredDns = 'cloudflare',
    this.customDns = '1.1.1.1, 9.9.9.9',
    this.mtu = 1500,
    this.homeWidgets = HomeWidget.defaults,
  });

  final String accentId;
  final AppBrightness brightness;
  final UiDensity density;
  final AppLanguage language;

  final bool autoStart;
  final bool startMinimized;
  final bool minimizeToTray;

  final bool killSwitch;
  final bool dnsLeakProtection;
  final bool ipv6Block;
  final bool tunMode;
  final bool bypassLocal;
  final bool bypassChina;
  final bool bypassRu;

  final bool autoConnectOnStart;
  final bool notifyOnDrop;
  final bool notifyOnAttack;

  final bool checkUpdates;
  final bool telemetryOptOut;
  final bool experimental;

  final String preferredDns;
  final String customDns;
  final int mtu;

  final List<HomeWidgetKind> homeWidgets;

  AppSettings copyWith({
    String? accentId,
    AppBrightness? brightness,
    UiDensity? density,
    AppLanguage? language,
    bool? autoStart,
    bool? startMinimized,
    bool? minimizeToTray,
    bool? killSwitch,
    bool? dnsLeakProtection,
    bool? ipv6Block,
    bool? tunMode,
    bool? bypassLocal,
    bool? bypassChina,
    bool? bypassRu,
    bool? autoConnectOnStart,
    bool? notifyOnDrop,
    bool? notifyOnAttack,
    bool? checkUpdates,
    bool? telemetryOptOut,
    bool? experimental,
    String? preferredDns,
    String? customDns,
    int? mtu,
    List<HomeWidgetKind>? homeWidgets,
  }) =>
      AppSettings(
        accentId: accentId ?? this.accentId,
        brightness: brightness ?? this.brightness,
        density: density ?? this.density,
        language: language ?? this.language,
        autoStart: autoStart ?? this.autoStart,
        startMinimized: startMinimized ?? this.startMinimized,
        minimizeToTray: minimizeToTray ?? this.minimizeToTray,
        killSwitch: killSwitch ?? this.killSwitch,
        dnsLeakProtection: dnsLeakProtection ?? this.dnsLeakProtection,
        ipv6Block: ipv6Block ?? this.ipv6Block,
        tunMode: tunMode ?? this.tunMode,
        bypassLocal: bypassLocal ?? this.bypassLocal,
        bypassChina: bypassChina ?? this.bypassChina,
        bypassRu: bypassRu ?? this.bypassRu,
        autoConnectOnStart: autoConnectOnStart ?? this.autoConnectOnStart,
        notifyOnDrop: notifyOnDrop ?? this.notifyOnDrop,
        notifyOnAttack: notifyOnAttack ?? this.notifyOnAttack,
        checkUpdates: checkUpdates ?? this.checkUpdates,
        telemetryOptOut: telemetryOptOut ?? this.telemetryOptOut,
        experimental: experimental ?? this.experimental,
        preferredDns: preferredDns ?? this.preferredDns,
        customDns: customDns ?? this.customDns,
        mtu: mtu ?? this.mtu,
        homeWidgets: homeWidgets ?? this.homeWidgets,
      );

  Map<String, dynamic> toJson() => {
        'accentId': accentId,
        'brightness': brightness.name,
        'density': density.name,
        'language': language.name,
        'autoStart': autoStart,
        'startMinimized': startMinimized,
        'minimizeToTray': minimizeToTray,
        'killSwitch': killSwitch,
        'dnsLeakProtection': dnsLeakProtection,
        'ipv6Block': ipv6Block,
        'tunMode': tunMode,
        'bypassLocal': bypassLocal,
        'bypassChina': bypassChina,
        'bypassRu': bypassRu,
        'autoConnectOnStart': autoConnectOnStart,
        'notifyOnDrop': notifyOnDrop,
        'notifyOnAttack': notifyOnAttack,
        'checkUpdates': checkUpdates,
        'telemetryOptOut': telemetryOptOut,
        'experimental': experimental,
        'preferredDns': preferredDns,
        'customDns': customDns,
        'mtu': mtu,
        'homeWidgets': homeWidgets.map((w) => w.name).toList(),
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
        accentId: j['accentId'] as String? ?? 'cyan',
        brightness: AppBrightness.values.firstWhere(
          (b) => b.name == j['brightness'],
          orElse: () => AppBrightness.dark,
        ),
        density: UiDensity.values.firstWhere(
          (d) => d.name == j['density'],
          orElse: () => UiDensity.standard,
        ),
        language: AppLanguage.values.firstWhere(
          (l) => l.name == j['language'],
          orElse: () => AppLanguage.ru,
        ),
        autoStart: j['autoStart'] as bool? ?? false,
        startMinimized: j['startMinimized'] as bool? ?? false,
        minimizeToTray: j['minimizeToTray'] as bool? ?? true,
        killSwitch: j['killSwitch'] as bool? ?? true,
        dnsLeakProtection: j['dnsLeakProtection'] as bool? ?? true,
        ipv6Block: j['ipv6Block'] as bool? ?? true,
        tunMode: j['tunMode'] as bool? ?? true,
        bypassLocal: j['bypassLocal'] as bool? ?? true,
        bypassChina: j['bypassChina'] as bool? ?? false,
        bypassRu: j['bypassRu'] as bool? ?? true,
        autoConnectOnStart: j['autoConnectOnStart'] as bool? ?? false,
        notifyOnDrop: j['notifyOnDrop'] as bool? ?? true,
        notifyOnAttack: j['notifyOnAttack'] as bool? ?? true,
        checkUpdates: j['checkUpdates'] as bool? ?? true,
        telemetryOptOut: j['telemetryOptOut'] as bool? ?? true,
        experimental: j['experimental'] as bool? ?? false,
        preferredDns: j['preferredDns'] as String? ?? 'cloudflare',
        customDns: j['customDns'] as String? ?? '1.1.1.1, 9.9.9.9',
        mtu: (j['mtu'] as num?)?.toInt() ?? 1500,
        homeWidgets: (j['homeWidgets'] as List?)
                ?.map((e) => HomeWidgetKind.values.firstWhere(
                      (k) => k.name == e,
                      orElse: () => HomeWidgetKind.connection,
                    ))
                .toList() ??
            HomeWidget.defaults,
      );
}
