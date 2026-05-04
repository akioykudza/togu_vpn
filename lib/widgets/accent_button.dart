import 'package:flutter/material.dart';

import '../app/theme/colors.dart';
import '../app/theme/design_tokens.dart';

class AccentButton extends StatelessWidget {
  const AccentButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.filled = true,
    this.padding,
    this.height = 38,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool filled;
  final EdgeInsetsGeometry? padding;
  final double height;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final onAccent = Theme.of(context).colorScheme.onPrimary;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(DT.r999),
        child: AnimatedContainer(
          duration: DT.anim,
          height: height,
          padding: padding ??
              EdgeInsets.symmetric(horizontal: icon != null ? 18 : 22),
          decoration: BoxDecoration(
            color: filled ? accent : AppColors.bgPanel,
            borderRadius: BorderRadius.circular(DT.r999),
            border: Border.all(
              color: filled ? Colors.transparent : AppColors.border,
            ),
            boxShadow: filled
                ? [
                    BoxShadow(
                      color: accent.withOpacity(0.45),
                      blurRadius: 22,
                      spreadRadius: -3,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 15,
                  color: filled ? onAccent : AppColors.textBase,
                ),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  color: filled ? onAccent : AppColors.textBase,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GhostChip extends StatelessWidget {
  const GhostChip({
    super.key,
    required this.label,
    this.icon,
    this.iconWidget,
    this.selected = false,
    this.onTap,
  });

  final String label;
  final IconData? icon;
  final Widget? iconWidget;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DT.r999),
        child: AnimatedContainer(
          duration: DT.anim,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? accent.withOpacity(0.14) : AppColors.bgPanel,
            borderRadius: BorderRadius.circular(DT.r999),
            border: Border.all(
              color: selected ? accent.withOpacity(0.55) : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (iconWidget != null) ...[
                iconWidget!,
                const SizedBox(width: 6),
              ] else if (icon != null) ...[
                Icon(
                  icon,
                  size: 14,
                  color: selected ? accent : AppColors.textMid,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  color: selected ? accent : AppColors.textBase,
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
