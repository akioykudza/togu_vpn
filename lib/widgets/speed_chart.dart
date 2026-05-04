import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../app/theme/colors.dart';
import '../models/connection_state.dart';

/// Renders a single jagged line for download speed using fl_chart.
/// We deliberately keep it minimal — same style as the macet.
class SpeedChart extends StatelessWidget {
  const SpeedChart({super.key, required this.history, this.height = 280});

  final List<TrafficSample> history;
  final double height;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final spots = _spots();
    final hasData = spots.length > 1;
    return SizedBox(
      height: height,
      child: hasData
          ? LineChart(
              LineChartData(
                minY: 0,
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineTouchData: const LineTouchData(enabled: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: false,
                    color: accent,
                    barWidth: 2.4,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          accent.withOpacity(0.30),
                          accent.withOpacity(0.0),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            )
          : const Center(
              child: Text(
                'Нет данных. Подключитесь к серверу — здесь появится график.',
                style: TextStyle(color: AppColors.textLow, fontSize: 12.5),
              ),
            ),
    );
  }

  List<FlSpot> _spots() {
    if (history.isEmpty) return [];
    return [
      for (var i = 0; i < history.length; i++)
        FlSpot(
          i.toDouble(),
          (history[i].downBps / (1024 * 1024 / 8)).clamp(0.5, 200.0),
        ),
    ];
  }
}
