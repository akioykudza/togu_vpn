import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/theme/colors.dart';
import '../app/theme/design_tokens.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/top_bar.dart';
import 'home_screen.dart';
import 'logs_screen.dart';
import 'servers_screen.dart';
import 'settings_screen.dart';
import 'subscriptions_screen.dart';

class ShellScreen extends ConsumerStatefulWidget {
  const ShellScreen({super.key});

  @override
  ConsumerState<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends ConsumerState<ShellScreen> {
  int _index = 0;

  static const _pages = <Widget>[
    HomeScreen(),
    ServersScreen(),
    SubscriptionsScreen(),
    LogsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter:
                  DottedPatternPainter(color: AppColors.dotted, spacing: 22),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-0.85, 0.85),
                    radius: 0.9,
                    colors: [
                      Theme.of(context).colorScheme.primary.withOpacity(0.10),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Column(
            children: [
              const TopBar(),
              Expanded(
                child: AnimatedSwitcher(
                  duration: DT.anim,
                  switchInCurve: DT.animCurve,
                  switchOutCurve: DT.animCurve,
                  transitionBuilder: (c, a) => FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0, 0.02),
                        end: Offset.zero,
                      ).animate(a),
                      child: c,
                    ),
                  ),
                  child: KeyedSubtree(
                    key: ValueKey(_index),
                    child: _pages[_index],
                  ),
                ),
              ),
              BottomNav(
                index: _index,
                onTap: (i) => setState(() => _index = i),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
