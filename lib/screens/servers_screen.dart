import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/theme/colors.dart';
import '../app/theme/design_tokens.dart';
import '../models/connection_state.dart';
import '../models/server.dart';
import '../state/providers.dart';
import '../widgets/accent_button.dart';
import '../widgets/flag_chip.dart';
import '../widgets/format.dart';
import '../widgets/glass_card.dart';

class ServersScreen extends ConsumerStatefulWidget {
  const ServersScreen({super.key});

  @override
  ConsumerState<ServersScreen> createState() => _ServersScreenState();
}

enum _RegionFilter { all, favorites, europe, asia, america }

class _ServersScreenState extends ConsumerState<ServersScreen> {
  String _query = '';
  _RegionFilter _filter = _RegionFilter.favorites;
  bool _sortByPing = true;

  static const _euCodes = {
    'FI',
    'NL',
    'DE',
    'SE',
    'CH',
    'GB',
    'FR',
    'NO',
    'DK',
    'PL',
    'ES',
    'IT',
    'AT',
    'BE',
    'PT',
    'IE',
    'CZ',
    'SK',
    'HU',
    'RO',
    'BG',
    'GR',
  };
  static const _asiaCodes = {
    'SG',
    'JP',
    'KR',
    'IN',
    'HK',
    'TW',
    'TH',
    'VN',
    'MY',
    'ID',
    'PH',
    'AE'
  };
  static const _amCodes = {'US', 'CA', 'BR', 'MX', 'AR', 'CL', 'CO'};

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(serversProvider);
    final pinging = ref.watch(pingControllerProvider);
    final conn = ref.watch(connectionProvider);

    var visible = all.where((s) {
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        if (!s.name.toLowerCase().contains(q) &&
            !(s.region?.toLowerCase().contains(q) ?? false) &&
            !s.protocol.label.toLowerCase().contains(q)) {
          return false;
        }
      }
      switch (_filter) {
        case _RegionFilter.all:
          return true;
        case _RegionFilter.favorites:
          return true; // MVP: no favorites yet
        case _RegionFilter.europe:
          return _euCodes.contains(s.countryCode);
        case _RegionFilter.asia:
          return _asiaCodes.contains(s.countryCode);
        case _RegionFilter.america:
          return _amCodes.contains(s.countryCode);
      }
    }).toList();

    if (_sortByPing) {
      visible.sort((a, b) {
        final ap = a.lastPingMs ?? 9999;
        final bp = b.lastPingMs ?? 9999;
        return ap.compareTo(bp);
      });
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(DT.s32, DT.s8, DT.s32, DT.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(total: all.length, pinging: pinging),
          const SizedBox(height: DT.s12),
          _SearchAndFilters(
            onSearch: (v) => setState(() => _query = v),
            filter: _filter,
            onFilter: (f) => setState(() => _filter = f),
            sortByPing: _sortByPing,
            onSortToggle: () => setState(() => _sortByPing = !_sortByPing),
          ),
          if (conn.status == VpnConnectionStatus.connected) ...[
            const SizedBox(height: DT.s12),
            _ActiveCard(conn: conn),
          ],
          const SizedBox(height: DT.s12),
          Expanded(
            child: GlassCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: visible.isEmpty
                  ? _EmptyState(hasAny: all.isNotEmpty)
                  : Column(
                      children: [
                        const _ColumnsHeader(),
                        const Divider(height: 1, color: AppColors.border),
                        Expanded(
                          child: Scrollbar(
                            child: ListView.separated(
                              padding: EdgeInsets.zero,
                              itemCount: visible.length,
                              separatorBuilder: (_, __) => const Divider(
                                  height: 1, color: AppColors.border),
                              itemBuilder: (_, i) => _ServerRow(
                                server: visible[i],
                                isCurrent: conn.server?.id == visible[i].id,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.total, required this.pinging});
  final int total;
  final bool pinging;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'УЗЛЫ  ·  $total АКТИВНЫХ',
              style: const TextStyle(
                fontSize: 10.5,
                letterSpacing: 1.6,
                color: AppColors.textLow,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            const Text('Серверы',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textHi,
                  letterSpacing: -0.4,
                )),
          ],
        )),
        AccentButton(
          label: pinging ? 'Проверка…' : 'Проверить пинг',
          icon: Icons.refresh_rounded,
          filled: false,
          onPressed: pinging
              ? null
              : () => ref.read(pingControllerProvider.notifier).pingAll(),
        ),
        const SizedBox(width: DT.s8),
        AccentButton(
          label: 'Авто-выбор',
          icon: Icons.bolt_rounded,
          onPressed: () {
            final all = ref.read(serversProvider);
            if (all.isEmpty) return;
            final sorted = [...all]..sort((a, b) =>
                (a.lastPingMs ?? 9999).compareTo(b.lastPingMs ?? 9999));
            final pick = sorted.first;
            ref.read(connectionProvider.notifier).switchTo(pick);
          },
        ),
      ],
    );
  }
}

class _SearchAndFilters extends StatelessWidget {
  const _SearchAndFilters({
    required this.onSearch,
    required this.filter,
    required this.onFilter,
    required this.sortByPing,
    required this.onSortToggle,
  });

  final ValueChanged<String> onSearch;
  final _RegionFilter filter;
  final ValueChanged<_RegionFilter> onFilter;
  final bool sortByPing;
  final VoidCallback onSortToggle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.bgPanel,
              borderRadius: BorderRadius.circular(DT.r12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(Icons.search_rounded,
                    size: 16, color: AppColors.textLow),
                const SizedBox(width: 8),
                Expanded(
                    child: TextField(
                  onChanged: onSearch,
                  style: const TextStyle(fontSize: 13),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    hintText: 'Поиск по имени, региону или протоколу…',
                    hintStyle: TextStyle(
                      color: AppColors.textLow,
                      fontSize: 13,
                    ),
                  ),
                )),
              ],
            ),
          ),
        ),
        const SizedBox(width: DT.s10),
        GhostChip(
          label: 'Избранные',
          icon: Icons.star_outline_rounded,
          selected: filter == _RegionFilter.favorites,
          onTap: () => onFilter(_RegionFilter.favorites),
        ),
        const SizedBox(width: 6),
        GhostChip(
          label: 'Европа',
          iconWidget: const _CountryDot(code: 'EU'),
          selected: filter == _RegionFilter.europe,
          onTap: () => onFilter(_RegionFilter.europe),
        ),
        const SizedBox(width: 6),
        GhostChip(
          label: 'Азия',
          iconWidget: const _CountryDot(code: 'AS'),
          selected: filter == _RegionFilter.asia,
          onTap: () => onFilter(_RegionFilter.asia),
        ),
        const SizedBox(width: 6),
        GhostChip(
          label: 'Америка',
          iconWidget: const _CountryDot(code: 'US'),
          selected: filter == _RegionFilter.america,
          onTap: () => onFilter(_RegionFilter.america),
        ),
        const SizedBox(width: 6),
        GhostChip(
          label: 'Пинг ${sortByPing ? "↑" : "↓"}',
          icon: Icons.tune_rounded,
          onTap: onSortToggle,
        ),
      ],
    );
  }
}

class _CountryDot extends StatelessWidget {
  const _CountryDot({required this.code});
  final String code;
  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: AppColors.bgPanelHi,
        shape: BoxShape.circle,
        border: Border.all(color: accent.withOpacity(0.4)),
      ),
      alignment: Alignment.center,
      child: Text(code.toLowerCase(),
          style: TextStyle(
            fontSize: 8,
            color: accent,
            fontWeight: FontWeight.w700,
          )),
    );
  }
}

class _ActiveCard extends ConsumerWidget {
  const _ActiveCard({required this.conn});
  final VpnSessionState conn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = Theme.of(context).colorScheme.primary;
    final s = conn.server;
    if (s == null) return const SizedBox.shrink();
    return GlassCard(
      padding: const EdgeInsets.all(DT.s16),
      borderColor: accent.withOpacity(0.4),
      child: Row(
        children: [
          FlagChip(countryCode: s.countryCode, size: 56),
          const SizedBox(width: DT.s14),
          Expanded(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(Icons.shield_outlined, size: 12, color: accent),
                const SizedBox(width: 4),
                Text('АКТИВНОЕ ПОДКЛЮЧЕНИЕ',
                    style: TextStyle(
                      color: accent,
                      letterSpacing: 1.6,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    )),
              ]),
              const SizedBox(height: 4),
              Text('${s.name} · ${s.region?.split('·').first.trim() ?? ""}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  )),
              const SizedBox(height: 4),
              Row(
                children: [
                  _Pill('Протокол: ${s.protocol.label}'),
                  const SizedBox(width: 12),
                  _Pill('Пинг: ${conn.pingMs ?? "—"} мс'),
                  const SizedBox(width: 12),
                  _Pill('Аплоад: ${formatSpeedMbps(conn.uploadBps)} МБ/с'),
                  const SizedBox(width: 12),
                  _Pill('Загрузка: ${formatSpeedMbps(conn.downloadBps)} МБ/с'),
                ],
              ),
            ],
          )),
          AccentButton(
            label: 'Сменить',
            icon: Icons.refresh_rounded,
            filled: false,
            onPressed: () {},
          ),
          const SizedBox(width: DT.s8),
          AccentButton(
            label: 'Отключить',
            icon: Icons.power_settings_new_rounded,
            onPressed: () => ref.read(connectionProvider.notifier).disconnect(),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(
          fontSize: 11.5,
          color: AppColors.textMid,
        ));
  }
}

class _ColumnsHeader extends StatelessWidget {
  const _ColumnsHeader();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: 10.5,
      letterSpacing: 1.6,
      color: AppColors.textLow,
      fontWeight: FontWeight.w700,
    );
    return const Padding(
      padding: EdgeInsets.fromLTRB(DT.s14, DT.s12, DT.s14, DT.s12),
      child: Row(children: [
        SizedBox(width: 56),
        SizedBox(width: DT.s12),
        Expanded(flex: 4, child: Text('СЕРВЕР  ·  РЕГИОН', style: style)),
        Expanded(flex: 2, child: Text('ПРОТОКОЛ', style: style)),
        Expanded(flex: 2, child: Text('ПИНГ', style: style)),
        Expanded(flex: 4, child: Text('НАГРУЗКА', style: style)),
        SizedBox(width: 110),
      ]),
    );
  }
}

class _ServerRow extends ConsumerWidget {
  const _ServerRow({required this.server, required this.isCurrent});

  final Server server;
  final bool isCurrent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = Theme.of(context).colorScheme.primary;
    final ping = server.lastPingMs;
    Color pingColor() {
      if (ping == null) return AppColors.textLow;
      if (ping < 80) return accent;
      if (ping < 140) return AppColors.warn;
      return AppColors.danger;
    }

    return InkWell(
      onTap: () => ref.read(connectionProvider.notifier).connect(server),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(DT.s14, DT.s12, DT.s14, DT.s12),
        child: Row(
          children: [
            FlagChip(countryCode: server.countryCode, size: 36),
            const SizedBox(width: DT.s12),
            Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      server.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13.5),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      server.region ?? server.host,
                      style: const TextStyle(
                          color: AppColors.textLow, fontSize: 11.5),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                )),
            Expanded(
                flex: 2, child: _ProtocolBadge(label: server.protocol.label)),
            Expanded(
                flex: 2,
                child: Row(children: [
                  Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: pingColor(),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                              color: pingColor().withOpacity(0.5),
                              blurRadius: 6)
                        ],
                      )),
                  const SizedBox(width: 8),
                  Text(ping != null ? '$ping мс' : '—',
                      style: TextStyle(
                          color: pingColor(),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600)),
                ])),
            Expanded(
                flex: 4,
                child: _LoadBar(load: server.loadPercent ?? _fakeLoad(server))),
            const SizedBox(width: DT.s12),
            SizedBox(
              width: 110,
              child: AccentButton(
                label: isCurrent ? 'Подключено' : 'Подключить',
                filled: isCurrent,
                onPressed: isCurrent
                    ? () => ref.read(connectionProvider.notifier).disconnect()
                    : () =>
                        ref.read(connectionProvider.notifier).switchTo(server),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Pseudo-random load percentage derived from the host so it stays stable.
  double _fakeLoad(Server s) {
    return (s.host.codeUnits.fold<int>(0, (a, b) => a + b) % 90 + 8) / 100.0;
  }
}

class _ProtocolBadge extends StatelessWidget {
  const _ProtocolBadge({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.bgPanelHi,
          borderRadius: BorderRadius.circular(DT.r6),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(label.toUpperCase(),
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: AppColors.textHi,
            )),
      ),
    );
  }
}

class _LoadBar extends StatelessWidget {
  const _LoadBar({required this.load});
  final double load;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Row(children: [
      Expanded(
          child: ClipRRect(
        borderRadius: BorderRadius.circular(DT.r6),
        child: Stack(
          children: [
            Container(height: 6, color: AppColors.border),
            FractionallySizedBox(
              widthFactor: load.clamp(0.05, 1.0),
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [accent.withOpacity(0.5), accent],
                  ),
                ),
              ),
            ),
          ],
        ),
      )),
      const SizedBox(width: 10),
      SizedBox(
          width: 36,
          child: Text('${(load * 100).round()}%',
              textAlign: TextAlign.right,
              style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textMid,
                  fontWeight: FontWeight.w600))),
    ]);
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.hasAny});
  final bool hasAny;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(DT.s32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.public_rounded,
                size: 48, color: AppColors.textDim),
            const SizedBox(height: DT.s12),
            Text(hasAny ? 'Ничего не найдено' : 'Нет узлов',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(
              hasAny
                  ? 'Попробуйте изменить фильтр или строку поиска.'
                  : 'Откройте «Подписки» и импортируйте URL — узлы появятся автоматически.',
              style: const TextStyle(color: AppColors.textLow, fontSize: 12.5),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
