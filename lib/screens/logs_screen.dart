import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/theme/colors.dart';
import '../app/theme/design_tokens.dart';
import '../models/log_entry.dart';
import '../state/providers.dart';
import '../widgets/accent_button.dart';
import '../widgets/glass_card.dart';

enum _Period { today, last24h, last7days, all }

class LogsScreen extends ConsumerStatefulWidget {
  const LogsScreen({super.key});

  @override
  ConsumerState<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends ConsumerState<LogsScreen> {
  final Set<LogLevel> _enabledLevels = {
    LogLevel.info,
    LogLevel.warn,
    LogLevel.error
  };
  final Set<String> _enabledSources = {...LogSource.all};
  bool _autoScroll = true;
  _Period _period = _Period.today;
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeScroll());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _maybeScroll() {
    if (!_autoScroll || !_scroll.hasClients) return;
    _scroll.animateTo(
      _scroll.position.maxScrollExtent,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(logsProvider);
    final cutoff = switch (_period) {
      _Period.today =>
        DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day),
      _Period.last24h => DateTime.now().subtract(const Duration(hours: 24)),
      _Period.last7days => DateTime.now().subtract(const Duration(days: 7)),
      _Period.all => DateTime.fromMillisecondsSinceEpoch(0),
    };
    final visible = all
        .where((l) =>
            _enabledLevels.contains(l.level) &&
            _enabledSources.contains(l.source) &&
            l.timestamp.isAfter(cutoff))
        .toList();

    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeScroll());

    final levelCounts = <LogLevel, int>{};
    for (final l in all) {
      levelCounts[l.level] = (levelCounts[l.level] ?? 0) + 1;
    }
    final sourceCounts = <String, int>{};
    for (final l in all) {
      sourceCounts[l.source] = (sourceCounts[l.source] ?? 0) + 1;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(DT.s32, DT.s8, DT.s32, DT.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(
            autoScroll: _autoScroll,
            onToggleAutoScroll: () =>
                setState(() => _autoScroll = !_autoScroll),
            onClear: () => ref.read(logsProvider.notifier).clear(),
            onCopy: () => _copy(visible),
          ),
          const SizedBox(height: DT.s12),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 240,
                  child: _Sidebar(
                    levelCounts: levelCounts,
                    sourceCounts: sourceCounts,
                    enabledLevels: _enabledLevels,
                    enabledSources: _enabledSources,
                    period: _period,
                    onPeriod: (p) => setState(() => _period = p),
                    onLevel: (lvl) => setState(() {
                      _enabledLevels.contains(lvl)
                          ? _enabledLevels.remove(lvl)
                          : _enabledLevels.add(lvl);
                    }),
                    onSource: (src) => setState(() {
                      _enabledSources.contains(src)
                          ? _enabledSources.remove(src)
                          : _enabledSources.add(src);
                    }),
                  ),
                ),
                const SizedBox(width: DT.s12),
                Expanded(
                  child: GlassCard(
                    padding: EdgeInsets.zero,
                    child: visible.isEmpty
                        ? const Center(
                            child: Text('Нет логов под текущие фильтры',
                                style: TextStyle(color: AppColors.textLow)))
                        : Scrollbar(
                            controller: _scroll,
                            child: ListView.separated(
                              controller: _scroll,
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              itemCount: visible.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 1),
                              itemBuilder: (_, i) => _LogRow(entry: visible[i]),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _copy(List<LogEntry> entries) {
    final txt = entries
        .map((e) =>
            '${_fmtTime(e.timestamp)} ${e.level.label.padRight(5)} [ ${e.source} ] ${e.message}')
        .join('\n');
    Clipboard.setData(ClipboardData(text: txt));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Логи скопированы в буфер обмена'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}

String _fmtTime(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:${t.second.toString().padLeft(2, '0')}.${t.millisecond.toString().padLeft(3, '0')}';

class _Header extends StatelessWidget {
  const _Header({
    required this.autoScroll,
    required this.onToggleAutoScroll,
    required this.onClear,
    required this.onCopy,
  });

  final bool autoScroll;
  final VoidCallback onToggleAutoScroll;
  final VoidCallback onClear;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      const Expanded(
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ПОТОК  ·  В РЕАЛЬНОМ ВРЕМЕНИ',
              style: TextStyle(
                fontSize: 10.5,
                letterSpacing: 1.6,
                color: AppColors.textLow,
                fontWeight: FontWeight.w600,
              )),
          SizedBox(height: 4),
          Text('Логи',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
              )),
        ],
      )),
      AccentButton(
          label: 'Копировать',
          icon: Icons.copy_rounded,
          filled: false,
          onPressed: onCopy),
      const SizedBox(width: DT.s8),
      AccentButton(
          label: 'Очистить',
          icon: Icons.delete_outline_rounded,
          filled: false,
          onPressed: onClear),
      const SizedBox(width: DT.s8),
      AccentButton(
          label: 'Авто-скролл',
          icon: autoScroll ? Icons.pause_rounded : Icons.play_arrow_rounded,
          filled: autoScroll,
          onPressed: onToggleAutoScroll),
    ]);
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.levelCounts,
    required this.sourceCounts,
    required this.enabledLevels,
    required this.enabledSources,
    required this.period,
    required this.onPeriod,
    required this.onLevel,
    required this.onSource,
  });

  final Map<LogLevel, int> levelCounts;
  final Map<String, int> sourceCounts;
  final Set<LogLevel> enabledLevels;
  final Set<String> enabledSources;
  final _Period period;
  final ValueChanged<_Period> onPeriod;
  final ValueChanged<LogLevel> onLevel;
  final ValueChanged<String> onSource;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Expanded(
          child: GlassCard(
        padding: const EdgeInsets.all(DT.s14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionLabel('Уровень', icon: Icons.tune_rounded),
            const SizedBox(height: DT.s10),
            for (final lvl in LogLevel.values)
              _ToggleRow(
                color: _levelColor(context, lvl),
                label: _levelLabel(lvl),
                count: levelCounts[lvl] ?? 0,
                enabled: enabledLevels.contains(lvl),
                onTap: () => onLevel(lvl),
              ),
            const SizedBox(height: DT.s16),
            const SectionLabel('Источник', icon: Icons.layers_outlined),
            const SizedBox(height: DT.s10),
            for (final src in LogSource.all)
              _SourceRow(
                source: src,
                count: sourceCounts[src] ?? 0,
                enabled: enabledSources.contains(src),
                onTap: () => onSource(src),
              ),
            const SizedBox(height: DT.s16),
            const SectionLabel('Период', icon: Icons.refresh_rounded),
            const SizedBox(height: DT.s10),
            for (final p in _Period.values)
              _PeriodRow(
                label: switch (p) {
                  _Period.today => 'Сегодня',
                  _Period.last24h => 'Последние 24 ч',
                  _Period.last7days => '7 дней',
                  _Period.all => 'Всё',
                },
                selected: p == period,
                onTap: () => onPeriod(p),
              ),
          ],
        ),
      )),
    ]);
  }

  String _levelLabel(LogLevel l) => switch (l) {
        LogLevel.info => 'Info',
        LogLevel.warn => 'Warn',
        LogLevel.error => 'Error',
        LogLevel.debug => 'Debug',
      };

  Color _levelColor(BuildContext context, LogLevel l) {
    final accent = Theme.of(context).colorScheme.primary;
    return switch (l) {
      LogLevel.info => accent,
      LogLevel.warn => AppColors.warn,
      LogLevel.error => AppColors.danger,
      LogLevel.debug => AppColors.textLow,
    };
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.color,
    required this.label,
    required this.count,
    required this.enabled,
    required this.onTap,
  });

  final Color color;
  final String label;
  final int count;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DT.r8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
        child: Row(children: [
          Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: enabled ? color : AppColors.border,
                shape: BoxShape.circle,
                boxShadow: enabled
                    ? [
                        BoxShadow(color: color.withOpacity(0.5), blurRadius: 6),
                      ]
                    : null,
              )),
          const SizedBox(width: 10),
          Expanded(
              child: Text(label,
                  style: TextStyle(
                    color: enabled ? AppColors.textHi : AppColors.textLow,
                    fontSize: 13,
                    fontWeight: enabled ? FontWeight.w600 : FontWeight.w500,
                  ))),
          Text(
              count > 999 ? '${(count / 1000).toStringAsFixed(1)} k' : '$count',
              style: const TextStyle(
                  color: AppColors.textLow,
                  fontSize: 11,
                  fontFeatures: [FontFeature.tabularFigures()])),
        ]),
      ),
    );
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({
    required this.source,
    required this.count,
    required this.enabled,
    required this.onTap,
  });

  final String source;
  final int count;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DT.r8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Row(children: [
          Expanded(
              child: Text(source,
                  style: TextStyle(
                    color: enabled ? AppColors.textHi : AppColors.textLow,
                    fontSize: 13,
                    fontWeight: enabled ? FontWeight.w600 : FontWeight.w500,
                  ))),
          Text('$count',
              style: const TextStyle(
                  color: AppColors.textLow,
                  fontSize: 11,
                  fontFeatures: [FontFeature.tabularFigures()])),
        ]),
      ),
    );
  }
}

class _PeriodRow extends StatelessWidget {
  const _PeriodRow(
      {required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DT.r8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
        child: Row(children: [
          Expanded(
              child: Text(label,
                  style: TextStyle(
                    color: selected ? AppColors.textHi : AppColors.textBase,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ))),
          if (selected)
            Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                )),
        ]),
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  const _LogRow({required this.entry});

  final LogEntry entry;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    Color levelColor() => switch (entry.level) {
          LogLevel.info => accent,
          LogLevel.warn => AppColors.warn,
          LogLevel.error => AppColors.danger,
          LogLevel.debug => AppColors.textLow,
        };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DT.s12, vertical: 4),
      child: DefaultTextStyle.merge(
        style: const TextStyle(
          fontFamily: 'monospace',
          fontSize: 12.5,
          height: 1.4,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                width: 110,
                child: Text(_fmtTime(entry.timestamp),
                    style: const TextStyle(color: AppColors.textLow))),
            const SizedBox(width: DT.s10),
            SizedBox(
                width: 50,
                child: Text(entry.level.label,
                    style: TextStyle(
                        color: levelColor(), fontWeight: FontWeight.w700))),
            const SizedBox(width: DT.s10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.bgPanelHi,
                borderRadius: BorderRadius.circular(DT.r6),
                border: Border.all(color: accent.withOpacity(0.35)),
              ),
              child: Text(entry.source,
                  style: TextStyle(color: accent, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(width: DT.s10),
            Expanded(
                child: SelectableText(entry.message,
                    style: const TextStyle(color: AppColors.textHi))),
          ],
        ),
      ),
    );
  }
}
