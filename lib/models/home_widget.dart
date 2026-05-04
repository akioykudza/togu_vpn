import 'package:flutter/material.dart';

/// All widgets the user can place on the home screen.
enum HomeWidgetKind {
  connection,
  pingOrb,
  speedChart,
  metricUpload,
  metricDownload,
  recentServers,
  ipPanel,
  trafficSummary,
  routeMode,
}

class HomeWidget {
  HomeWidget._();

  static const defaults = <HomeWidgetKind>[
    HomeWidgetKind.connection,
    HomeWidgetKind.pingOrb,
    HomeWidgetKind.metricUpload,
    HomeWidgetKind.metricDownload,
    HomeWidgetKind.speedChart,
    HomeWidgetKind.ipPanel,
    HomeWidgetKind.recentServers,
  ];

  static String label(HomeWidgetKind k) => switch (k) {
        HomeWidgetKind.connection => 'Соединение',
        HomeWidgetKind.pingOrb => 'Ping-индикатор',
        HomeWidgetKind.speedChart => 'График скорости',
        HomeWidgetKind.metricUpload => 'Метрика отдачи',
        HomeWidgetKind.metricDownload => 'Метрика загрузки',
        HomeWidgetKind.recentServers => 'Недавние серверы',
        HomeWidgetKind.ipPanel => 'IP-адреса',
        HomeWidgetKind.trafficSummary => 'Трафик за сессию',
        HomeWidgetKind.routeMode => 'Режим маршрута',
      };

  static IconData icon(HomeWidgetKind k) => switch (k) {
        HomeWidgetKind.connection => Icons.shield_outlined,
        HomeWidgetKind.pingOrb => Icons.network_check_rounded,
        HomeWidgetKind.speedChart => Icons.show_chart_rounded,
        HomeWidgetKind.metricUpload => Icons.arrow_upward_rounded,
        HomeWidgetKind.metricDownload => Icons.arrow_downward_rounded,
        HomeWidgetKind.recentServers => Icons.history_rounded,
        HomeWidgetKind.ipPanel => Icons.public_rounded,
        HomeWidgetKind.trafficSummary => Icons.swap_vert_rounded,
        HomeWidgetKind.routeMode => Icons.alt_route_rounded,
      };
}
