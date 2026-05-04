import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/theme/colors.dart';
import '../app/theme/design_tokens.dart';
import '../models/connection_state.dart';
import '../models/home_widget.dart';
import '../models/server.dart';
import '../state/providers.dart';
import '../widgets/accent_button.dart';
import '../widgets/flag_chip.dart';
import '../widgets/format.dart';
import '../widgets/glass_card.dart';
import '../widgets/ping_orb.dart';
import '../widgets/speed_chart.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Timer? _redrawTimer;

  @override
  void initState() {
    super.initState();
    // Force redraw every second so the elapsed timer ticks.
    _redrawTimer =
        Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _redrawTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final conn = ref.watch(connectionProvider);
    final accent = Theme.of(context).colorScheme.primary;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(DT.s32, DT.s8, DT.s32, DT.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(connection: conn),
          const SizedBox(height: DT.s14),
          LayoutBuilder(builder: (context, c) {
            final wide = c.maxWidth > 1100;
            final left = <Widget>[];
            final right = <Widget>[];
            for (final w in settings.homeWidgets) {
              final widget = _buildWidget(w, conn);
              if (widget == null) continue;
              if (wide) {
                _isLeft(w) ? left.add(widget) : right.add(widget);
              } else {
                left.add(widget);
              }
            }
            if (!wide) {
              return Column(
                children: [
                  for (final w in left) ...[
                    w,
                    const SizedBox(height: DT.s12),
                  ],
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 5,
                  child: Column(
                    children: [
                      for (final w in left) ...[
                        w,
                        const SizedBox(height: DT.s12)
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: DT.s12),
                Expanded(
                  flex: 5,
                  child: Column(
                    children: [
                      for (final w in right) ...[
                        w,
                        const SizedBox(height: DT.s12)
                      ],
                    ],
                  ),
                ),
              ],
            );
          }),
          const SizedBox(height: DT.s12),
          _CustomizeBar(accent: accent),
        ],
      ),
    );
  }

  bool _isLeft(HomeWidgetKind k) => switch (k) {
        HomeWidgetKind.connection ||
        HomeWidgetKind.recentServers ||
        HomeWidgetKind.ipPanel =>
          true,
        _ => false,
      };

  Widget? _buildWidget(HomeWidgetKind k, VpnSessionState conn) {
    switch (k) {
      case HomeWidgetKind.connection:
        return _ConnectionCard(conn: conn);
      case HomeWidgetKind.pingOrb:
        return null; // rendered inside ConnectionCard
      case HomeWidgetKind.speedChart:
        return _SpeedCard(
            history: conn.history, up: conn.uploadBps, down: conn.downloadBps);
      case HomeWidgetKind.metricUpload:
      case HomeWidgetKind.metricDownload:
        return null; // we render both in a row below
      case HomeWidgetKind.recentServers:
        return const _RecentServersCard();
      case HomeWidgetKind.ipPanel:
        return const _IpCard();
      case HomeWidgetKind.trafficSummary:
        return _TrafficSummaryCard(conn: conn);
      case HomeWidgetKind.routeMode:
        return null;
    }
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.connection});

  final VpnSessionState connection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = Theme.of(context).colorScheme.primary;
    final loc = connection.server?.region ?? 'Не подключено';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.location_on_outlined,
                      size: 14, color: AppColors.textLow),
                  const SizedBox(width: 6),
                  Text(
                    loc.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10.5,
                      letterSpacing: 1.6,
                      color: AppColors.textLow,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: DT.s12),
                  Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: AppColors.border,
                        shape: BoxShape.circle,
                      )),
                  const SizedBox(width: DT.s12),
                  const Text(
                    'V1.0  ·  BUILD 2026.04',
                    style: TextStyle(
                      fontSize: 10.5,
                      letterSpacing: 1.6,
                      color: AppColors.textLow,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: connection.status == VpnConnectionStatus.connected
                          ? 'Защищено · '
                          : 'Готово к подключению · ',
                      style: const TextStyle(
                        color: AppColors.textMid,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text: loc,
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                style: const TextStyle(
                  fontSize: 26,
                  height: 1.1,
                  letterSpacing: -0.4,
                ),
              ),
            ],
          ),
        ),
        GhostChip(
          label: 'Профиль · Streaming',
          icon: Icons.layers_outlined,
          onTap: () {},
        ),
        const SizedBox(width: DT.s8),
        GhostChip(
          label: 'Маршрут',
          icon: Icons.alt_route_rounded,
          onTap: () {},
        ),
      ],
    );
  }
}

class _ConnectionCard extends ConsumerWidget {
  const _ConnectionCard({required this.conn});

  final VpnSessionState conn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = Theme.of(context).colorScheme.primary;
    final server = conn.server;
    final connected = conn.status == VpnConnectionStatus.connected;
    final connecting = conn.status == VpnConnectionStatus.connecting;

    return GlassCard(
      padding: const EdgeInsets.all(DT.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: connected ? accent : AppColors.textLow,
                  shape: BoxShape.circle,
                  boxShadow: connected
                      ? [
                          BoxShadow(
                              color: accent.withOpacity(0.6), blurRadius: 8)
                        ]
                      : null,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                connected
                    ? 'ПОДКЛЮЧЕНО · ЗАЩИЩЕНО'
                    : connecting
                        ? 'ПОДКЛЮЧЕНИЕ…'
                        : 'НЕ ПОДКЛЮЧЕНО',
                style: TextStyle(
                  color: connected ? accent : AppColors.textLow,
                  fontSize: 10.5,
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: DT.s8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      server?.region
                              ?.split('·')
                              .first
                              .trim()
                              .split(',')
                              .first ??
                          'Выберите сервер',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      server?.host ??
                          'Чтобы подключиться, импортируйте подписку',
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textBase,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: DT.s10),
                    if (server != null) _ServerMeta(server: server, conn: conn),
                    const SizedBox(height: DT.s14),
                    Row(
                      children: [
                        AccentButton(
                          label: connected
                              ? 'Отключиться · ${formatDuration(conn.elapsed)}'
                              : connecting
                                  ? 'Подключение…'
                                  : 'Подключиться',
                          icon: Icons.power_settings_new_rounded,
                          onPressed: () {
                            if (connected) {
                              ref
                                  .read(connectionProvider.notifier)
                                  .disconnect();
                            } else if (server != null) {
                              ref
                                  .read(connectionProvider.notifier)
                                  .connect(server);
                            } else {
                              final servers = ref.read(serversProvider);
                              if (servers.isNotEmpty) {
                                ref
                                    .read(connectionProvider.notifier)
                                    .connect(servers.first);
                              }
                            }
                          },
                        ),
                        const SizedBox(width: DT.s8),
                        AccentButton(
                          label: 'Сменить',
                          icon: Icons.refresh_rounded,
                          filled: false,
                          onPressed: () {
                            DefaultTabController.maybeOf(context)?.animateTo(1);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: DT.s16),
              PingOrb(pingMs: conn.pingMs, size: 130),
            ],
          ),
        ],
      ),
    );
  }
}

class _ServerMeta extends StatelessWidget {
  const _ServerMeta({required this.server, required this.conn});

  final Server server;
  final VpnSessionState conn;

  @override
  Widget build(BuildContext context) {
    final dot = Container(
        width: 3,
        height: 3,
        decoration: const BoxDecoration(
          color: AppColors.textLow,
          shape: BoxShape.circle,
        ));
    return Row(
      children: [
        _MetaText(server.protocol.label, bold: true),
        const SizedBox(width: 8),
        dot,
        const SizedBox(width: 8),
        _MetaText('${server.tls ? "TLS · " : ""}AES-256'),
        const SizedBox(width: 8),
        dot,
        const SizedBox(width: 8),
        _MetaText(
          conn.startedAt != null
              ? 'с ${conn.startedAt!.hour.toString().padLeft(2, '0')}:${conn.startedAt!.minute.toString().padLeft(2, '0')}'
              : 'не подключено',
          bold: true,
        ),
      ],
    );
  }
}

class _MetaText extends StatelessWidget {
  const _MetaText(this.text, {this.bold = false});
  final String text;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: bold ? AppColors.textHi : AppColors.textMid,
        fontSize: 12,
        fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
      ),
    );
  }
}

class _SpeedCard extends StatelessWidget {
  const _SpeedCard(
      {required this.history, required this.up, required this.down});
  final List history;
  final double up;
  final double down;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
                child: _MetricCard(
              icon: Icons.arrow_upward_rounded,
              label: 'ОТДАЧА',
              value: formatSpeedMbps(up),
              unit: 'МБ/с',
              accent: accent,
              delta: '+12% за час',
            )),
            const SizedBox(width: DT.s10),
            Expanded(
                child: _MetricCard(
              icon: Icons.arrow_downward_rounded,
              label: 'ЗАГРУЗКА',
              value: formatSpeedMbps(down),
              unit: 'МБ/с',
              accent: accent,
              delta: '+34% за час',
            )),
          ],
        ),
        const SizedBox(height: DT.s10),
        GlassCard(
          padding: const EdgeInsets.all(DT.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const SectionLabel('Скорость · 24 ч',
                      icon: Icons.access_time),
                  const Spacer(),
                  Text('↑ ${formatSpeedMbps(up)}',
                      style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.w700,
                          fontSize: 12)),
                  const SizedBox(width: 14),
                  Text('↓ ${formatSpeedMbps(down)}',
                      style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.w700,
                          fontSize: 12)),
                ],
              ),
              const SizedBox(height: DT.s12),
              SpeedChart(history: history.cast(), height: 220),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.accent,
    required this.delta,
  });

  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final Color accent;
  final String delta;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(DT.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: accent),
              const SizedBox(width: 6),
              Text(label,
                  style: const TextStyle(
                    fontSize: 10.5,
                    letterSpacing: 1.6,
                    color: AppColors.textLow,
                    fontWeight: FontWeight.w600,
                  )),
            ],
          ),
          const SizedBox(height: DT.s8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textHi,
                    height: 1,
                  )),
              const SizedBox(width: 6),
              Text(unit,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMid,
                  )),
            ],
          ),
          const SizedBox(height: 4),
          Text(delta,
              style: TextStyle(
                color: accent,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              )),
        ],
      ),
    );
  }
}

class _RecentServersCard extends ConsumerWidget {
  const _RecentServersCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentServersProvider);
    final accent = Theme.of(context).colorScheme.primary;
    return GlassCard(
      padding: const EdgeInsets.all(DT.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const SectionLabel('Недавние серверы', icon: Icons.history_rounded),
            const Spacer(),
            Text('${recent.length}',
                style: TextStyle(
                  color: accent,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                )),
          ]),
          const SizedBox(height: DT.s12),
          if (recent.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: DT.s12),
              child: Text(
                'Импортируйте подписку — здесь появятся последние использованные узлы.',
                style: TextStyle(color: AppColors.textLow, fontSize: 12),
              ),
            ),
          for (final s in recent) _RecentRow(server: s),
        ],
      ),
    );
  }
}

class _RecentRow extends ConsumerWidget {
  const _RecentRow({required this.server});

  final Server server;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          FlagChip(countryCode: server.countryCode, size: 28),
          const SizedBox(width: DT.s10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(server.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    )),
                Text(server.region ?? server.host,
                    style: const TextStyle(
                      color: AppColors.textLow,
                      fontSize: 11,
                    )),
              ],
            ),
          ),
          if (server.lastPingMs != null)
            Text('${server.lastPingMs} мс',
                style: TextStyle(
                    color: accent, fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(width: DT.s8),
          IconButton(
            tooltip: 'Подключиться',
            icon: Icon(Icons.play_arrow_rounded, color: accent, size: 18),
            onPressed: () =>
                ref.read(connectionProvider.notifier).connect(server),
          ),
        ],
      ),
    );
  }
}

class _IpCard extends ConsumerWidget {
  const _IpCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ip = ref.watch(ipInfoProvider);
    return GlassCard(
      padding: const EdgeInsets.all(DT.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel('IP-адреса', icon: Icons.public_rounded),
          const SizedBox(height: DT.s12),
          ip.when(
            loading: () => const _IpSkeleton(),
            error: (_, __) => const _IpRow(label: 'Ошибка', value: '—'),
            data: (info) => Column(
              children: [
                _IpRow(label: 'Локальный', value: info.local ?? '—'),
                const SizedBox(height: 8),
                _IpRow(
                  label: 'Публичный',
                  value: info.public ?? '—',
                  trailing: info.country,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IpRow extends StatelessWidget {
  const _IpRow({required this.label, required this.value, this.trailing});

  final String label;
  final String value;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 90,
          child: Text(label,
              style: const TextStyle(
                color: AppColors.textLow,
                fontSize: 11.5,
                letterSpacing: 0.4,
              )),
        ),
        Text(value,
            style: const TextStyle(
              fontFamily: 'monospace',
              color: AppColors.textHi,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            )),
        const Spacer(),
        if (trailing != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.bgPanelHi,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(trailing!,
                style: const TextStyle(
                    fontSize: 10.5, fontWeight: FontWeight.w700)),
          ),
      ],
    );
  }
}

class _IpSkeleton extends StatelessWidget {
  const _IpSkeleton();
  @override
  Widget build(BuildContext context) {
    return const Column(children: [
      _IpRow(label: 'Локальный', value: 'определяю…'),
      SizedBox(height: 8),
      _IpRow(label: 'Публичный', value: 'определяю…'),
    ]);
  }
}

class _TrafficSummaryCard extends StatelessWidget {
  const _TrafficSummaryCard({required this.conn});

  final VpnSessionState conn;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(DT.s16),
      child: Row(
        children: [
          Expanded(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('Отдано'),
              const SizedBox(height: 6),
              Text(formatBytes(conn.totalUp),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  )),
            ],
          )),
          Container(width: 1, height: 36, color: AppColors.border),
          const SizedBox(width: DT.s12),
          Expanded(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('Загружено'),
              const SizedBox(height: 6),
              Text(formatBytes(conn.totalDown),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  )),
            ],
          )),
        ],
      ),
    );
  }
}

class _CustomizeBar extends ConsumerWidget {
  const _CustomizeBar({required this.accent});
  final Color accent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GhostChip(
      icon: Icons.tune_rounded,
      label: 'Настроить виджеты',
      onTap: () => _showCustomizer(context, ref),
    );
  }

  void _showCustomizer(BuildContext context, WidgetRef ref) {
    final settings = ref.read(settingsProvider);
    final selected = settings.homeWidgets.toSet();

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Dialog(
          backgroundColor: AppColors.bgPanel,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DT.r16),
            side: const BorderSide(color: AppColors.border),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.all(DT.s20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Виджеты главной',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      )),
                  const SizedBox(height: 4),
                  const Text(
                      'Включите или выключите карточки. Порядок сохраняется автоматически.',
                      style: TextStyle(color: AppColors.textLow, fontSize: 12)),
                  const SizedBox(height: DT.s14),
                  for (final k in HomeWidgetKind.values)
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: Text(HomeWidget.label(k)),
                      secondary: Icon(HomeWidget.icon(k), size: 18),
                      value: selected.contains(k),
                      onChanged: (v) {
                        setState(() {
                          if (v) {
                            selected.add(k);
                          } else {
                            selected.remove(k);
                          }
                        });
                      },
                    ),
                  const SizedBox(height: DT.s12),
                  Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                    AccentButton(
                      label: 'Сбросить',
                      filled: false,
                      onPressed: () => setState(() {
                        selected
                          ..clear()
                          ..addAll(HomeWidget.defaults);
                      }),
                    ),
                    const SizedBox(width: 8),
                    AccentButton(
                      label: 'Сохранить',
                      onPressed: () {
                        ref.read(settingsProvider.notifier).update(
                              (s) => s.copyWith(
                                homeWidgets: HomeWidgetKind.values
                                    .where(selected.contains)
                                    .toList(),
                              ),
                            );
                        Navigator.pop(ctx);
                      },
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
