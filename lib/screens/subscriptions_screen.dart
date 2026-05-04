import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/theme/colors.dart';
import '../app/theme/design_tokens.dart';
import '../models/subscription.dart';
import '../state/providers.dart';
import '../widgets/accent_button.dart';
import '../widgets/format.dart';
import '../widgets/glass_card.dart';

class SubscriptionsScreen extends ConsumerWidget {
  const SubscriptionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(subscriptionsProvider);
    final active =
        list.where((s) => s.status == SubscriptionStatus.active).length;
    final expired = list.where((s) => s.isExpired).length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(DT.s32, DT.s8, DT.s32, DT.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(active: active, expired: expired),
          const SizedBox(height: DT.s12),
          if (list.isEmpty)
            const Expanded(child: _EmptyState())
          else
            Expanded(
              child: Scrollbar(
                child: ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: DT.s10),
                  itemBuilder: (_, i) => _SubscriptionCard(sub: list[i]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.active, required this.expired});
  final int active;
  final int expired;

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
              expired > 0
                  ? 'АКТИВНЫХ: $active  ·  ПРОСРОЧЕНА $expired'
                  : 'АКТИВНЫХ: $active',
              style: const TextStyle(
                fontSize: 10.5,
                letterSpacing: 1.6,
                color: AppColors.textLow,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            const Text('Подписки',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                )),
          ],
        )),
        AccentButton(
          label: 'Синхр.',
          icon: Icons.refresh_rounded,
          filled: false,
          onPressed: () =>
              ref.read(subscriptionsProvider.notifier).refreshAll(),
        ),
        const SizedBox(width: DT.s8),
        AccentButton(
          label: 'Добавить подписку',
          icon: Icons.add_rounded,
          onPressed: () => _openAddDialog(context, ref),
        ),
      ],
    );
  }

  Future<void> _openAddDialog(BuildContext context, WidgetRef ref) async {
    final urlCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    bool useCustomName = false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Dialog(
          backgroundColor: AppColors.bgPanel,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DT.r16),
            side: const BorderSide(color: AppColors.border),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Padding(
              padding: const EdgeInsets.all(DT.s20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Добавить подписку',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  const Text(
                    'Имя подтянется из заголовка подписки автоматически.\n'
                    'Можно вставить URL или ключ доступа.',
                    style: TextStyle(color: AppColors.textLow, fontSize: 12),
                  ),
                  const SizedBox(height: DT.s16),
                  _Field(
                    label: 'URL или ключ',
                    controller: urlCtrl,
                    hint: 'https://sub.example.com/…',
                  ),
                  const SizedBox(height: DT.s12),
                  Row(children: [
                    Switch.adaptive(
                      value: useCustomName,
                      onChanged: (v) => setState(() => useCustomName = v),
                    ),
                    const SizedBox(width: 8),
                    const Text('Задать имя вручную'),
                  ]),
                  if (useCustomName) ...[
                    const SizedBox(height: DT.s8),
                    _Field(label: 'Имя', controller: nameCtrl),
                  ],
                  const SizedBox(height: DT.s16),
                  Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                    AccentButton(
                      label: 'Отмена',
                      filled: false,
                      onPressed: () => Navigator.pop(ctx, false),
                    ),
                    const SizedBox(width: 8),
                    AccentButton(
                      label: 'Добавить',
                      onPressed: () => Navigator.pop(ctx, true),
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (ok == true && urlCtrl.text.trim().isNotEmpty) {
      await ref.read(subscriptionsProvider.notifier).add(
            url: urlCtrl.text.trim(),
            customName: useCustomName ? nameCtrl.text.trim() : null,
          );
    }
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.controller, this.hint});
  final String label;
  final TextEditingController controller;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(),
            style: const TextStyle(
              color: AppColors.textLow,
              fontSize: 10.5,
              letterSpacing: 1.6,
              fontWeight: FontWeight.w600,
            )),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.textDim),
            filled: true,
            fillColor: AppColors.bgRaised,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(DT.r12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(DT.r12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
          ),
        ),
      ],
    );
  }
}

class _SubscriptionCard extends ConsumerWidget {
  const _SubscriptionCard({required this.sub});

  final Subscription sub;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = Theme.of(context).colorScheme.primary;
    final expired = sub.isExpired;
    return GlassCard(
      padding: const EdgeInsets.all(DT.s16),
      borderColor: expired ? AppColors.danger.withOpacity(0.4) : null,
      child: Row(
        children: [
          _SubIcon(kind: sub.iconKind, accent: accent),
          const SizedBox(width: DT.s14),
          Expanded(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(sub.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  )),
              const SizedBox(height: 4),
              Wrap(
                spacing: 14,
                runSpacing: 4,
                children: [
                  _Meta(label: 'Plan:', value: sub.plan ?? '—'),
                  _Meta(label: 'Серверов:', value: '${sub.serverCount}'),
                  _Meta(
                    label: 'Срок:',
                    value: formatExpiry(sub.expiresAt),
                    danger: expired,
                  ),
                  if (sub.autoRenew)
                    const _Meta(label: 'Авто-продление:', value: 'вкл'),
                  if (expired)
                    const Text('Просрочена',
                        style: TextStyle(
                          color: AppColors.danger,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        )),
                ],
              ),
            ],
          )),
          const SizedBox(width: DT.s12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(children: [
                const Text('Использовано',
                    style: TextStyle(color: AppColors.textLow, fontSize: 11)),
                const SizedBox(width: 12),
                Text(
                  '${formatBytes(sub.usedBytes)} / ${sub.totalBytes == null ? "∞" : formatBytes(sub.totalBytes!)}',
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ]),
              const SizedBox(height: 6),
              SizedBox(
                width: 320,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(DT.r6),
                  child: Stack(children: [
                    Container(height: 6, color: AppColors.border),
                    FractionallySizedBox(
                      widthFactor: sub.usageFraction.clamp(0.0, 1.0),
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [accent.withOpacity(0.5), accent],
                          ),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          ),
          const SizedBox(width: DT.s12),
          AccentButton(
            label: 'Обновить',
            icon: Icons.refresh_rounded,
            filled: false,
            onPressed: () =>
                ref.read(subscriptionsProvider.notifier).refresh(sub.id),
          ),
          const SizedBox(width: 6),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_horiz_rounded),
            color: AppColors.bgPanelHi,
            onSelected: (v) {
              switch (v) {
                case 'rename':
                  _renameDialog(context, ref);
                  break;
                case 'interval':
                  _intervalDialog(context, ref);
                  break;
                case 'delete':
                  ref.read(subscriptionsProvider.notifier).remove(sub.id);
                  break;
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'rename', child: Text('Переименовать')),
              PopupMenuItem(
                  value: 'interval', child: Text('Интервал обновления')),
              PopupMenuItem(value: 'delete', child: Text('Удалить')),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _renameDialog(BuildContext ctx, WidgetRef ref) async {
    final c = TextEditingController(text: sub.name);
    final ok = await showDialog<bool>(
      context: ctx,
      builder: (d) => AlertDialog(
        backgroundColor: AppColors.bgPanel,
        title: const Text('Переименовать'),
        content: TextField(controller: c, autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(d, false),
              child: const Text('Отмена')),
          TextButton(
              onPressed: () => Navigator.pop(d, true), child: const Text('OK')),
        ],
      ),
    );
    if (ok == true && c.text.trim().isNotEmpty) {
      ref.read(subscriptionsProvider.notifier).rename(sub.id, c.text.trim());
    }
  }

  Future<void> _intervalDialog(BuildContext ctx, WidgetRef ref) async {
    final hours = await showDialog<int>(
      context: ctx,
      builder: (d) => SimpleDialog(
        backgroundColor: AppColors.bgPanel,
        title: const Text('Интервал обновления'),
        children: [
          for (final h in [1, 6, 12, 24, 48, 168])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(d, h),
              child: Text(h < 24 ? '$h ч' : '${h ~/ 24} дн'),
            ),
        ],
      ),
    );
    if (hours != null) {
      ref
          .read(subscriptionsProvider.notifier)
          .setRefreshInterval(sub.id, hours);
    }
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.label, required this.value, this.danger = false});
  final String label;
  final String value;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(children: [
        TextSpan(
            text: '$label ',
            style: const TextStyle(
              color: AppColors.textLow,
              fontSize: 12,
            )),
        TextSpan(
            text: value,
            style: TextStyle(
              color: danger ? AppColors.danger : AppColors.textHi,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            )),
      ]),
    );
  }
}

class _SubIcon extends StatelessWidget {
  const _SubIcon({required this.kind, required this.accent});
  final SubscriptionIcon kind;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final icon = switch (kind) {
      SubscriptionIcon.star => Icons.star_rounded,
      SubscriptionIcon.shield => Icons.shield_rounded,
      SubscriptionIcon.globe => Icons.public_rounded,
      SubscriptionIcon.layers => Icons.layers_rounded,
      SubscriptionIcon.bolt => Icons.bolt_rounded,
    };
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.bgPanelHi,
        borderRadius: BorderRadius.circular(DT.r12),
        border: Border.all(color: accent.withOpacity(0.45)),
        boxShadow: [
          BoxShadow(
              color: accent.withOpacity(0.18),
              blurRadius: 18,
              spreadRadius: -3),
        ],
      ),
      child: Icon(icon, color: accent, size: 24),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.calendar_today_outlined,
              size: 48, color: AppColors.textDim),
          SizedBox(height: DT.s12),
          Text('Подписок пока нет',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              )),
          SizedBox(height: 4),
          Text(
            'Нажмите «Добавить подписку», чтобы импортировать URL или ключ.',
            style: TextStyle(color: AppColors.textLow, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}
