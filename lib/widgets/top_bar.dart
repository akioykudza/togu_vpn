import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/theme/colors.dart';
import '../app/theme/design_tokens.dart';
import '../models/connection_state.dart';
import '../state/providers.dart';
import 'flag_chip.dart';

class TopBar extends ConsumerWidget {
  const TopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conn = ref.watch(connectionProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(DT.s24, DT.s14, DT.s24, DT.s4),
      child: Row(
        children: [
          const _Logo(),
          const Spacer(),
          if (conn.status == VpnConnectionStatus.connected)
            _ConnectionChip(conn),
          const SizedBox(width: DT.s10),
          _IconBtn(icon: Icons.notifications_none_rounded, onTap: () {}),
          const SizedBox(width: DT.s6),
          _IconBtn(icon: Icons.search_rounded, onTap: () {}),
        ],
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();
  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.bgRaised,
            borderRadius: BorderRadius.circular(DT.r12),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: accent.withOpacity(0.18),
                blurRadius: 24,
                spreadRadius: -2,
              ),
            ],
          ),
          child: Center(
            child: Icon(Icons.bolt_rounded, color: accent, size: 22),
          ),
        ),
        const SizedBox(width: DT.s12),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Togu.',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
                color: AppColors.textHi,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'private vpn  ·  v1.0',
              style: TextStyle(
                fontSize: 10.5,
                letterSpacing: 1.6,
                color: AppColors.textLow,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ConnectionChip extends StatelessWidget {
  const _ConnectionChip(this.conn);

  final VpnSessionState conn;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final s = conn.server;
    final elapsed = conn.elapsed;
    final timer =
        '${elapsed.inHours.toString().padLeft(2, '0')}:${(elapsed.inMinutes % 60).toString().padLeft(2, '0')}:${(elapsed.inSeconds % 60).toString().padLeft(2, '0')}';
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 5, 14, 5),
      decoration: BoxDecoration(
        color: AppColors.bgPanel,
        borderRadius: BorderRadius.circular(DT.r999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FlagChip(countryCode: s?.countryCode, size: 32),
          const SizedBox(width: DT.s10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _shortLocation(s),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textHi,
                ),
              ),
              const SizedBox(height: 1),
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: accent.withOpacity(0.6),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Подключено · ${conn.pingMs ?? "—"} мс',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMid,
                      letterSpacing: 0.1,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(width: DT.s14),
          Container(width: 1, height: 30, color: AppColors.border),
          const SizedBox(width: DT.s12),
          Text(
            timer,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: accent,
              letterSpacing: 0.5,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  String _shortLocation(dynamic server) {
    if (server == null) return 'Подключено';
    final region = server.region as String?;
    if (region != null && region.isNotEmpty) {
      return region.split('·').first.trim();
    }
    return server.name as String;
  }
}

class _IconBtn extends StatelessWidget {
  const _IconBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DT.r999),
        child: Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          child: Icon(icon, size: 18, color: AppColors.textBase),
        ),
      ),
    );
  }
}
