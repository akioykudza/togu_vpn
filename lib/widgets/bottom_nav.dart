import 'package:flutter/material.dart';

import '../app/theme/colors.dart';
import '../app/theme/design_tokens.dart';

class NavItem {
  const NavItem(this.label, this.icon);
  final String label;
  final IconData icon;
}

const navItems = <NavItem>[
  NavItem('Главная', Icons.grid_view_rounded),
  NavItem('Серверы', Icons.public_rounded),
  NavItem('Подписки', Icons.calendar_today_rounded),
  NavItem('Логи', Icons.receipt_long_rounded),
  NavItem('Настройки', Icons.settings_outlined),
];

class BottomNav extends StatelessWidget {
  const BottomNav({super.key, required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(DT.s24, DT.s8, DT.s24, DT.s14),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.bgPanel.withOpacity(0.85),
          borderRadius: BorderRadius.circular(DT.r999),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < navItems.length; i++)
              _NavButton(
                item: navItems[i],
                selected: i == index,
                onTap: () => onTap(i),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final onAccent = Theme.of(context).colorScheme.onPrimary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: AnimatedContainer(
        duration: DT.anim,
        curve: DT.animCurve,
        decoration: BoxDecoration(
          color: selected ? accent : Colors.transparent,
          borderRadius: BorderRadius.circular(DT.r999),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: accent.withOpacity(0.45),
                    blurRadius: 18,
                    spreadRadius: -2,
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(DT.r999),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: DT.s16,
                vertical: 8,
              ),
              child: Row(
                children: [
                  Icon(
                    item.icon,
                    size: 17,
                    color: selected ? onAccent : AppColors.textMid,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    item.label,
                    style: TextStyle(
                      color: selected ? onAccent : AppColors.textMid,
                      fontSize: 13.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
