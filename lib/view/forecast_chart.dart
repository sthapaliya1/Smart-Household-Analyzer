import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../model/forecast_model.dart';

const Color predictedColor = Color(0xFF09510A);
const Color actualColor = Color(0xFF1565C0);
const Color historyColor = Color(0xFF90A4AE);

/// Predicted vs actual consumption.
///
/// * up to 24 hours: hourly kW (for a 1-hour forecast the 24 input hours are
///   drawn too, so the single predicted point has context),
/// * longer forecasts: daily kWh.
class ForecastChart extends StatelessWidget {
  final ForecastResult result;

  const ForecastChart({super.key, required this.result});

  bool get isDaily => result.horizonHours > 24;

  String get unit => isDaily ? 'kWh' : 'kW';

  @override
  Widget build(BuildContext context) {
    final data = isDaily ? _dailySeries() : _hourlySeries();

    final allValues = [
      for (final line in data.lines)
        for (final spot in line.spots)
          if (!spot.isNull()) spot.y,
    ];
    final maxValue = allValues.isEmpty ? 1.0 : allValues.reduce(math.max);
    final maxY = maxValue <= 0 ? 1.0 : maxValue * 1.2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            for (final item in data.legend)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 14,
                    height: 4,
                    decoration: BoxDecoration(
                      color: item.color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      item.label,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
          ],
        ),

        const SizedBox(height: 12),

        Container(
          width: double.infinity,
          height: 270,
          padding: const EdgeInsets.fromLTRB(4, 20, 18, 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF7FAF7),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: (data.labels.length - 1).toDouble(),
              minY: 0,
              maxY: maxY,
              gridData: const FlGridData(show: true),
              borderData: FlBorderData(show: false),
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  fitInsideHorizontally: true,
                  fitInsideVertically: true,
                  getTooltipItems: (spots) => [
                    for (final spot in spots)
                      LineTooltipItem(
                        '${spot.y.toStringAsFixed(2)} $unit',
                        TextStyle(
                          color: spot.bar.color,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  axisNameWidget: Text(
                    unit,
                    style: const TextStyle(fontSize: 11),
                  ),
                  axisNameSize: 18,
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    getTitlesWidget: (value, meta) {
                      if (value == meta.max) return const SizedBox.shrink();
                      return Text(
                        meta.formattedValue,
                        style: const TextStyle(fontSize: 10),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: data.labelInterval.toDouble(),
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      // fl_chart also labels the last x value; skip it
                      // when it is off the interval so it can't crowd
                      // its neighbour.
                      if (index < 0 ||
                          index >= data.labels.length ||
                          value != index.toDouble() ||
                          index % data.labelInterval != 0) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          data.labels[index],
                          style: const TextStyle(fontSize: 10),
                        ),
                      );
                    },
                  ),
                ),
              ),
              lineBarsData: data.lines,
            ),
          ),
        ),
      ],
    );
  }

  _ChartSeries _hourlySeries() {
    final forecast = result.forecast;
    // For a single predicted hour, show the 24 input hours before it.
    final includeHistory = forecast.length == 1;
    final offset = includeHistory ? result.history.length : 0;

    final labels = [
      if (includeHistory)
        for (final h in result.history) _hourLabel(h.time),
      for (final p in forecast) _hourLabel(p.time),
    ];

    final lines = <LineChartBarData>[];
    final legend = <_LegendItem>[];

    if (includeHistory) {
      lines.add(
        _line(
          [
            for (var i = 0; i < result.history.length; i++)
              FlSpot(i.toDouble(), result.history[i].kw),
          ],
          historyColor,
          barWidth: 2,
        ),
      );
      legend.add(const _LegendItem('Past 24 h (model input)', historyColor));
    }

    final hasActual = forecast.any((p) => p.actualKw != null);
    if (hasActual) {
      lines.add(
        _line(
          [
            if (includeHistory) FlSpot(offset - 1.0, result.history.last.kw),
            for (var i = 0; i < forecast.length; i++)
              forecast[i].actualKw == null
                  ? FlSpot.nullSpot
                  : FlSpot((i + offset).toDouble(), forecast[i].actualKw!),
          ],
          actualColor,
          dashed: true,
          showDots: forecast.length <= 24,
        ),
      );
      legend.add(const _LegendItem('Actual', actualColor));
    }

    lines.add(
      _line(
        [
          if (includeHistory) FlSpot(offset - 1.0, result.history.last.kw),
          for (var i = 0; i < forecast.length; i++)
            FlSpot((i + offset).toDouble(), forecast[i].predictedKw),
        ],
        predictedColor,
        showDots: forecast.length <= 24,
        fill: !includeHistory,
      ),
    );
    legend.insert(0, const _LegendItem('LSTM predicted', predictedColor));

    return _ChartSeries(
      labels: labels,
      lines: lines,
      legend: legend,
      labelInterval: includeHistory ? 4 : 3,
    );
  }

  _ChartSeries _dailySeries() {
    final days = result.dailyEnergy;
    final hasActual = days.any((d) => d.actualKwh != null);
    return _ChartSeries(
      labels: [for (final d in days) '${d.day.month}/${d.day.day}'],
      labelInterval: days.length > 10 ? 5 : 1,
      legend: [
        const _LegendItem('LSTM predicted (kWh/day)', predictedColor),
        if (hasActual) const _LegendItem('Actual (kWh/day)', actualColor),
      ],
      lines: [
        if (hasActual)
          _line(
            [
              for (var i = 0; i < days.length; i++)
                days[i].actualKwh == null
                    ? FlSpot.nullSpot
                    : FlSpot(i.toDouble(), days[i].actualKwh!),
            ],
            actualColor,
            dashed: true,
            showDots: days.length <= 10,
          ),
        _line(
          [
            for (var i = 0; i < days.length; i++)
              FlSpot(i.toDouble(), days[i].predictedKwh),
          ],
          predictedColor,
          showDots: days.length <= 10,
          fill: true,
        ),
      ],
    );
  }

  static LineChartBarData _line(
    List<FlSpot> spots,
    Color color, {
    bool dashed = false,
    bool showDots = false,
    bool fill = false,
    double barWidth = 3,
  }) {
    return LineChartBarData(
      spots: spots,
      isCurved: false,
      color: color,
      barWidth: barWidth,
      dashArray: dashed ? const [6, 4] : null,
      dotData: FlDotData(show: showDots),
      belowBarData: BarAreaData(
        show: fill,
        color: color.withValues(alpha: 0.10),
      ),
    );
  }

  static String _hourLabel(DateTime time) =>
      time.hour.toString().padLeft(2, '0');
}

class _LegendItem {
  final String label;
  final Color color;

  const _LegendItem(this.label, this.color);
}

class _ChartSeries {
  final List<String> labels;
  final List<LineChartBarData> lines;
  final List<_LegendItem> legend;
  final int labelInterval;

  const _ChartSeries({
    required this.labels,
    required this.lines,
    required this.legend,
    required this.labelInterval,
  });
}
