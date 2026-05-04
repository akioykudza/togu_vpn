import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/theme/app_theme.dart';
import '../app/theme/colors.dart';
import '../app/theme/design_tokens.dart';
import '../models/settings.dart';
import '../state/providers.dart';
import '../widgets/accent_button.dart';
import '../widgets/glass_card.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late AppSettings _draft;
  bool _accentExpanded = true;

  @override
  void initState() {
    super.initState();
    _draft = ref.read(settingsProvider);
  }

  bool get _dirty {
    final cur = ref.read(settingsProvider).toJson();
    return cur.toString() != _draft.toJson().toString();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(DT.s32, DT.s8, DT.s32, DT.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(
            dirty: _dirty,
            onReset: () => setState(() => _draft = AppSettings()),
            onSave: () {
              ref.read(settingsProvider.notifier).update((_) => _draft);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Настройки сохранены'),
                    duration: Duration(seconds: 2)),
              );
            },
          ),
          const SizedBox(height: DT.s12),
          Expanded(
            child: Scrollbar(
              child: ListView(
                children: [
                  _Section(
                    title: 'Внешний вид',
                    subtitle: 'акцент, тема, плотность',
                    icon: Icons.palette_outlined,
                    child: _AppearanceSection(
                      draft: _draft,
                      expanded: _accentExpanded,
                      onExpand: () =>
                          setState(() => _accentExpanded = !_accentExpanded),
                      onChange: (s) => setState(() => _draft = s),
                    ),
                  ),
                  const SizedBox(height: DT.s10),
                  _Section(
                    title: 'Общие',
                    subtitle: 'язык, автозапуск, обновления',
                    icon: Icons.settings_outlined,
                    child: _GeneralSection(
                      draft: _draft,
                      onChange: (s) => setState(() => _draft = s),
                    ),
                  ),
                  const SizedBox(height: DT.s10),
                  _Section(
                    title: 'Подключение',
                    subtitle: 'TUN, kill switch, маршрут',
                    icon: Icons.shield_outlined,
                    child: _ConnectionSection(
                      draft: _draft,
                      onChange: (s) => setState(() => _draft = s),
                    ),
                  ),
                  const SizedBox(height: DT.s10),
                  _Section(
                    title: 'Безопасность и сеть',
                    subtitle: 'утечки, DNS, MTU',
                    icon: Icons.lock_outline_rounded,
                    child: _SecuritySection(
                      draft: _draft,
                      onChange: (s) => setState(() => _draft = s),
                    ),
                  ),
                  const SizedBox(height: DT.s10),
                  _Section(
                    title: 'Уведомления и приватность',
                    subtitle: 'события, телеметрия',
                    icon: Icons.notifications_outlined,
                    child: _NotificationsSection(
                      draft: _draft,
                      onChange: (s) => setState(() => _draft = s),
                    ),
                  ),
                  const SizedBox(height: DT.s10),
                  _Section(
                    title: 'Расширенные',
                    subtitle: 'beta, экспериментальные функции',
                    icon: Icons.science_outlined,
                    child: _AdvancedSection(
                      draft: _draft,
                      onChange: (s) => setState(() => _draft = s),
                    ),
                  ),
                  const SizedBox(height: DT.s24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(
      {required this.dirty, required this.onReset, required this.onSave});
  final bool dirty;
  final VoidCallback onReset;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      const Expanded(
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('V1.0.0  ·  BUILD 2026.04',
              style: TextStyle(
                fontSize: 10.5,
                letterSpacing: 1.6,
                color: AppColors.textLow,
                fontWeight: FontWeight.w600,
              )),
          SizedBox(height: 4),
          Text('Настройки',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
              )),
        ],
      )),
      AccentButton(
          label: 'Сбросить',
          icon: Icons.refresh_rounded,
          filled: false,
          onPressed: onReset),
      const SizedBox(width: DT.s8),
      AccentButton(
        label: 'Сохранить',
        icon: Icons.bolt_rounded,
        onPressed: dirty ? onSave : null,
      ),
    ]);
  }
}

class _Section extends StatefulWidget {
  const _Section({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.child,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Widget child;

  @override
  State<_Section> createState() => _SectionState();
}

class _SectionState extends State<_Section> {
  bool _open = true;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => setState(() => _open = !_open),
            borderRadius: BorderRadius.circular(DT.r16),
            child: Padding(
              padding:
                  const EdgeInsets.fromLTRB(DT.s16, DT.s14, DT.s16, DT.s14),
              child: Row(children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.bgPanelHi,
                    borderRadius: BorderRadius.circular(DT.r10),
                    border: Border.all(color: accent.withOpacity(0.4)),
                  ),
                  child: Icon(widget.icon, size: 16, color: accent),
                ),
                const SizedBox(width: DT.s12),
                Text(widget.title.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.6,
                      color: AppColors.textHi,
                      fontWeight: FontWeight.w700,
                    )),
                const SizedBox(width: DT.s12),
                Expanded(
                  child: Text(widget.subtitle,
                      style: const TextStyle(
                          color: AppColors.textLow, fontSize: 12)),
                ),
                AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: DT.anim,
                  child: const Icon(Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textLow),
                ),
              ]),
            ),
          ),
          AnimatedSize(
            duration: DT.anim,
            curve: DT.animCurve,
            child: _open
                ? Padding(
                    padding:
                        const EdgeInsets.fromLTRB(DT.s16, 0, DT.s16, DT.s16),
                    child: widget.child,
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _AppearanceSection extends StatelessWidget {
  const _AppearanceSection({
    required this.draft,
    required this.expanded,
    required this.onExpand,
    required this.onChange,
  });

  final AppSettings draft;
  final bool expanded;
  final VoidCallback onExpand;
  final ValueChanged<AppSettings> onChange;

  @override
  Widget build(BuildContext context) {
    final selected = AccentPalette.byId(draft.accentId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: onExpand,
          borderRadius: BorderRadius.circular(DT.r12),
          child: Container(
            padding: const EdgeInsets.all(DT.s12),
            decoration: BoxDecoration(
              color: AppColors.bgRaised,
              borderRadius: BorderRadius.circular(DT.r12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: selected.color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: selected.color.withOpacity(0.5),
                        blurRadius: 14,
                        spreadRadius: -2),
                  ],
                ),
              ),
              const SizedBox(width: DT.s12),
              const Expanded(
                  child: Text('Акцентный цвет',
                      style: TextStyle(fontWeight: FontWeight.w600))),
              Text('${selected.name} · ${selected.hex}',
                  style:
                      const TextStyle(color: AppColors.textLow, fontSize: 12)),
              const SizedBox(width: 6),
              AnimatedRotation(
                turns: expanded ? 0.5 : 0,
                duration: DT.anim,
                child: const Icon(Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textLow),
              ),
            ]),
          ),
        ),
        AnimatedSize(
          duration: DT.anim,
          curve: DT.animCurve,
          child: expanded
              ? _SwatchGrid(
                  selectedId: draft.accentId,
                  onSelect: (s) => onChange(draft.copyWith(accentId: s.id)),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(height: DT.s10),
        _RowField(
          title: 'Цветовая схема',
          subtitle: 'Тёмная (рекомендуется)',
          trailing: _Dropdown<AppBrightness>(
            value: draft.brightness,
            items: const {
              AppBrightness.dark: 'Тёмная',
              AppBrightness.light: 'Светлая',
              AppBrightness.system: 'Авто',
            },
            onChanged: (v) => onChange(draft.copyWith(brightness: v)),
          ),
        ),
        _RowField(
          title: 'Плотность интерфейса',
          subtitle: 'Стандартная — больше воздуха',
          trailing: _Dropdown<UiDensity>(
            value: draft.density,
            items: const {
              UiDensity.compact: 'Компактная',
              UiDensity.standard: 'Стандартная',
              UiDensity.cozy: 'Уютная',
            },
            onChanged: (v) => onChange(draft.copyWith(density: v)),
          ),
        ),
      ],
    );
  }
}

class _SwatchGrid extends StatelessWidget {
  const _SwatchGrid({required this.selectedId, required this.onSelect});

  final String selectedId;
  final ValueChanged<AccentSwatch> onSelect;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: DT.s10),
      child: GridView.count(
        crossAxisCount: 4,
        crossAxisSpacing: DT.s8,
        mainAxisSpacing: DT.s8,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 3.6,
        children: [
          for (final s in AccentPalette.all)
            _Swatch(
                swatch: s,
                selected: s.id == selectedId,
                onTap: () => onSelect(s)),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch(
      {required this.swatch, required this.selected, required this.onTap});

  final AccentSwatch swatch;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DT.r10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: DT.s10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.bgRaised,
          borderRadius: BorderRadius.circular(DT.r10),
          border: Border.all(
            color: selected ? swatch.color : AppColors.border,
            width: selected ? 1.6 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                      color: swatch.color.withOpacity(0.4),
                      blurRadius: 16,
                      spreadRadius: -3)
                ]
              : null,
        ),
        child: Row(children: [
          Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: swatch.color,
                shape: BoxShape.circle,
              )),
          const SizedBox(width: DT.s8),
          Expanded(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(swatch.name,
                  style: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.w700)),
              Text(swatch.hex,
                  style: const TextStyle(
                      color: AppColors.textLow,
                      fontSize: 9.5,
                      letterSpacing: 0.6)),
            ],
          )),
          if (selected)
            Icon(Icons.check_circle_rounded, color: swatch.color, size: 16),
        ]),
      ),
    );
  }
}

class _RowField extends StatelessWidget {
  const _RowField({required this.title, this.subtitle, required this.trailing});

  final String title;
  final String? subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DT.s8),
      child: Container(
        padding: const EdgeInsets.fromLTRB(DT.s12, DT.s10, DT.s10, DT.s10),
        decoration: BoxDecoration(
          color: AppColors.bgRaised,
          borderRadius: BorderRadius.circular(DT.r12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(children: [
          Expanded(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w600)),
              if (subtitle != null)
                Text(subtitle!,
                    style: const TextStyle(
                        color: AppColors.textLow, fontSize: 11.5)),
            ],
          )),
          trailing,
        ]),
      ),
    );
  }
}

class _Dropdown<T> extends StatelessWidget {
  const _Dropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final T value;
  final Map<T, String> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: DT.s10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.bgPanelHi,
        borderRadius: BorderRadius.circular(DT.r999),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButton<T>(
        value: value,
        underline: const SizedBox.shrink(),
        dropdownColor: AppColors.bgPanelHi,
        icon: const Icon(Icons.keyboard_arrow_down_rounded,
            color: AppColors.textLow, size: 18),
        items: [
          for (final e in items.entries)
            DropdownMenuItem(
                value: e.key,
                child: Text(e.value, style: const TextStyle(fontSize: 12.5))),
        ],
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return _RowField(
      title: title,
      subtitle: subtitle,
      trailing: Switch.adaptive(value: value, onChanged: onChanged),
    );
  }
}

class _GeneralSection extends StatelessWidget {
  const _GeneralSection({required this.draft, required this.onChange});
  final AppSettings draft;
  final ValueChanged<AppSettings> onChange;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      _RowField(
        title: 'Язык интерфейса',
        subtitle: 'Текущий: ${_langLabel(draft.language)}',
        trailing: _Dropdown<AppLanguage>(
          value: draft.language,
          items: const {
            AppLanguage.ru: 'Русский',
            AppLanguage.en: 'English',
            AppLanguage.system: 'Авто',
          },
          onChanged: (v) => onChange(draft.copyWith(language: v)),
        ),
      ),
      _SwitchRow(
        title: 'Автозапуск',
        subtitle: 'Включается при входе в Windows',
        value: draft.autoStart,
        onChanged: (v) => onChange(draft.copyWith(autoStart: v)),
      ),
      _SwitchRow(
        title: 'Запускать свернутым',
        subtitle: 'Прятать главное окно при старте',
        value: draft.startMinimized,
        onChanged: (v) => onChange(draft.copyWith(startMinimized: v)),
      ),
      _SwitchRow(
        title: 'Сворачивать в трей',
        subtitle: 'Закрытие окна сворачивает приложение, а не закрывает',
        value: draft.minimizeToTray,
        onChanged: (v) => onChange(draft.copyWith(minimizeToTray: v)),
      ),
      _SwitchRow(
        title: 'Проверять обновления',
        subtitle: 'Раз в день проверять новые версии Togu',
        value: draft.checkUpdates,
        onChanged: (v) => onChange(draft.copyWith(checkUpdates: v)),
      ),
    ]);
  }

  String _langLabel(AppLanguage l) => switch (l) {
        AppLanguage.ru => 'Русский',
        AppLanguage.en => 'English',
        AppLanguage.system => 'Авто',
      };
}

class _ConnectionSection extends StatelessWidget {
  const _ConnectionSection({required this.draft, required this.onChange});
  final AppSettings draft;
  final ValueChanged<AppSettings> onChange;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      _SwitchRow(
        title: 'Режим TUN',
        subtitle:
            'Прозрачный туннель для всего трафика. Wintun — без прав администратора',
        value: draft.tunMode,
        onChanged: (v) => onChange(draft.copyWith(tunMode: v)),
      ),
      _SwitchRow(
        title: 'Kill switch',
        subtitle: 'Блокирует трафик при разрыве VPN-сессии',
        value: draft.killSwitch,
        onChanged: (v) => onChange(draft.copyWith(killSwitch: v)),
      ),
      _SwitchRow(
        title: 'Авто-подключение при старте',
        subtitle: 'Сразу подключаться к последнему серверу',
        value: draft.autoConnectOnStart,
        onChanged: (v) => onChange(draft.copyWith(autoConnectOnStart: v)),
      ),
      _SwitchRow(
        title: 'Обход локальной сети',
        subtitle: 'Не маршрутизировать LAN/loopback через VPN',
        value: draft.bypassLocal,
        onChanged: (v) => onChange(draft.copyWith(bypassLocal: v)),
      ),
      _SwitchRow(
        title: 'Обход RU IP',
        subtitle: 'Российский трафик идёт напрямую (RuStore, банки и т.п.)',
        value: draft.bypassRu,
        onChanged: (v) => onChange(draft.copyWith(bypassRu: v)),
      ),
      _SwitchRow(
        title: 'Обход CN IP',
        subtitle: 'Полезно при подключении из материкового Китая',
        value: draft.bypassChina,
        onChanged: (v) => onChange(draft.copyWith(bypassChina: v)),
      ),
    ]);
  }
}

class _SecuritySection extends StatelessWidget {
  const _SecuritySection({required this.draft, required this.onChange});
  final AppSettings draft;
  final ValueChanged<AppSettings> onChange;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      _SwitchRow(
        title: 'Защита от DNS-утечек',
        subtitle: 'Все DNS-запросы идут через зашифрованный канал',
        value: draft.dnsLeakProtection,
        onChanged: (v) => onChange(draft.copyWith(dnsLeakProtection: v)),
      ),
      _SwitchRow(
        title: 'Блокировать IPv6',
        subtitle: 'Предотвращает утечки через IPv6 при отсутствии IPv6 на VPN',
        value: draft.ipv6Block,
        onChanged: (v) => onChange(draft.copyWith(ipv6Block: v)),
      ),
      _RowField(
        title: 'Предпочтительный DNS',
        subtitle: 'Используется внутри VPN-туннеля',
        trailing: _Dropdown<String>(
          value: draft.preferredDns,
          items: const {
            'cloudflare': 'Cloudflare DoH',
            'google': 'Google DoH',
            'quad9': 'Quad9 DoT',
            'system': 'Системный',
            'custom': 'Свой',
          },
          onChanged: (v) => onChange(draft.copyWith(preferredDns: v)),
        ),
      ),
      _RowField(
        title: 'MTU',
        subtitle: 'По умолчанию 1500. Уменьшайте при проблемах с потерями',
        trailing: SizedBox(
          width: 90,
          child: TextFormField(
            initialValue: draft.mtu.toString(),
            textAlign: TextAlign.right,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: AppColors.bgPanelHi,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(DT.r999),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
            onChanged: (v) {
              final m = int.tryParse(v);
              if (m != null) onChange(draft.copyWith(mtu: m));
            },
          ),
        ),
      ),
    ]);
  }
}

class _NotificationsSection extends StatelessWidget {
  const _NotificationsSection({required this.draft, required this.onChange});
  final AppSettings draft;
  final ValueChanged<AppSettings> onChange;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      _SwitchRow(
        title: 'Сообщать о разрыве',
        subtitle: 'Системное уведомление при потере соединения',
        value: draft.notifyOnDrop,
        onChanged: (v) => onChange(draft.copyWith(notifyOnDrop: v)),
      ),
      _SwitchRow(
        title: 'Сообщать о подозрительной активности',
        subtitle: 'TLS-аномалии, фейковые сертификаты и т.д.',
        value: draft.notifyOnAttack,
        onChanged: (v) => onChange(draft.copyWith(notifyOnAttack: v)),
      ),
      _SwitchRow(
        title: 'Не отправлять телеметрию',
        subtitle: 'Togu не собирает анонимных метрик использования',
        value: draft.telemetryOptOut,
        onChanged: (v) => onChange(draft.copyWith(telemetryOptOut: v)),
      ),
    ]);
  }
}

class _AdvancedSection extends StatelessWidget {
  const _AdvancedSection({required this.draft, required this.onChange});
  final AppSettings draft;
  final ValueChanged<AppSettings> onChange;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      _SwitchRow(
        title: 'Экспериментальные функции',
        subtitle: 'Beta-инструменты могут быть нестабильны',
        value: draft.experimental,
        onChanged: (v) => onChange(draft.copyWith(experimental: v)),
      ),
    ]);
  }
}
