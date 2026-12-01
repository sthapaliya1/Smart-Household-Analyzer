import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../services/historical_data_service.dart';
import 'app_theme.dart';

class UsageHistoryScreen extends StatefulWidget {
  const UsageHistoryScreen({super.key});

  @override
  State<UsageHistoryScreen> createState() => _UsageHistoryScreenState();
}

class _UsageHistoryScreenState extends State<UsageHistoryScreen> {
  static const Color ecoGreen = Color(0xFF09510A);

  DateTime selectedDate = DateTime(2006, 12, 17);
  String selectedPeriod = '24 Hours';

  bool isLoading = false;
  String? errorMessage;
  bool dateInitialized = false;
  int requestId = 0;

  List<double?> energyUsage = [];
  List<String> timeLabels = [];
  List<bool> completeRecords = [];

  static String get apiBaseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://127.0.0.1:8000';
  }

  late final HistoricalDataService historicalService = HistoricalDataService(
    baseUrl: apiBaseUrl,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!dateInitialized) {
      final argument = ModalRoute.of(context)?.settings.arguments;

      if (argument is DateTime) {
        selectedDate = argument;
      }

      dateInitialized = true;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) loadHistory();
      });
    }
  }

  String apiDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }

  Future<void> chooseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2006, 12, 16),
      lastDate: DateTime(2010, 11, 26),
    );

    if (picked != null && mounted) {
      setState(() => selectedDate = picked);
      await loadHistory();
    }
  }

  Future<void> changePeriod(String period) async {
    if (selectedPeriod == period) return;

    setState(() => selectedPeriod = period);
    await loadHistory();
  }

  Future<void> loadHistory() async {
    final currentRequest = ++requestId;
    final date = selectedDate;
    final period = selectedPeriod;

    setState(() {
      isLoading = true;
      errorMessage = null;
      energyUsage = [];
      timeLabels = [];
      completeRecords = [];
    });

    try {
      final List<double?> values = [];
      final List<String> labels = [];
      final List<bool> completeness = [];

      if (period == '1 Hour' || period == '24 Hours') {
        final result = await historicalService.getDailySummary(apiDate(date));

        final readings = result['hourly_usage'] as List;

        if (period == '1 Hour') {
          // Last recorded hour of the selected date.
          final target = '${apiDate(date)}T23:00:00';

          final matching = readings.where((reading) {
            final row = reading as Map;
            return row['timestamp'].toString() == target;
          }).toList();

          if (matching.isEmpty) {
            values.add(null);
            completeness.add(false);
          } else {
            final reading = matching.first as Map;
            final power = reading['power_kw'];

            // Mean kW over one hour corresponds to kWh.
            values.add(power is num ? power.toDouble() : null);
            completeness.add(power is num);
          }

          labels.add('23:00');
        } else {
          for (final item in readings) {
            final reading = item as Map;
            final timestamp = DateTime.parse(reading['timestamp'].toString());

            final power = reading['power_kw'];

            values.add(power is num ? power.toDouble() : null);

            labels.add('${timestamp.hour.toString().padLeft(2, '0')}:00');

            completeness.add(power is num);
          }
        }
      } else {
        final count = period == '7 Days' ? 7 : 30;

        final startDate = DateTime(
          date.year,
          date.month,
          date.day,
        ).subtract(Duration(days: count - 1));

        debugPrint(
          'Usage History request: '
          '${apiDate(startDate)} to ${apiDate(date)}',
        );

        final result = await historicalService.getDailyHistory(
          startDate: apiDate(startDate),
          endDate: apiDate(date),
        );

        debugPrint('Usage History response: $result');

        final days = result['days'] as List;

        for (final item in days) {
          final row = item as Map;
          final day = DateTime.parse(row['date'].toString());

          final energy = row['total_energy_kwh'];
          final complete = row['is_complete'] == true;

          final validHours = (row['valid_hours'] as num?)?.toInt() ?? 0;

          values.add(
            energy is num && validHours > 0 ? energy.toDouble() : null,
          );

          completeness.add(complete);

          labels.add('${day.month}/${day.day}');
        }
      }

      if (!mounted || currentRequest != requestId) return;

      setState(() {
        energyUsage = values;
        timeLabels = labels;
        completeRecords = completeness;
      });
    } catch (error) {
      if (!mounted || currentRequest != requestId) return;

      setState(() {
        errorMessage = error.toString();
      });
    } finally {
      if (mounted && currentRequest == requestId) {
        setState(() => isLoading = false);
      }
    }
  }

  List<double> get validValues =>
      energyUsage.whereType<double>().where((value) => value.isFinite).toList();

  double get totalEnergy => validValues.fold(0.0, (sum, value) => sum + value);

  double get averageEnergy =>
      validValues.isEmpty ? 0 : totalEnergy / validValues.length;

  double get highestEnergy =>
      validValues.isEmpty ? 0 : validValues.reduce((a, b) => a > b ? a : b);

  double get lowestEnergy =>
      validValues.isEmpty ? 0 : validValues.reduce((a, b) => a < b ? a : b);

  String get intervalName =>
      selectedPeriod == '7 Days' || selectedPeriod == '30 Days'
      ? 'day'
      : 'hour';

  bool get hasMissingRecords => energyUsage.any((value) => value == null);

  String formatReading(double? value) {
    return value == null ? 'Unavailable' : '${value.toStringAsFixed(2)} kWh';
  }

  Widget section(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.borderColor),
      ),
      child: child,
    );
  }

  Widget metricCard(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: context.themed(const Color(0xFFF2F8F2), const Color(0xFF1F2A1F)),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: context.themed(Colors.grey.shade300, Colors.white24),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Colors.blueGrey),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSummary() {
    final available = validValues.length;

    return section(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Energy Summary',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Recorded electricity consumption by $intervalName.',
            style: const TextStyle(fontSize: 14, color: Colors.blueGrey),
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) => GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              // Phones: fixed tile height so the cards can't get too short
              // for their text. Wider screens keep the original ratio.
              gridDelegate: constraints.maxWidth < 500
                  ? const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      mainAxisExtent: 96,
                    )
                  : const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      childAspectRatio: 2.5,
                    ),
              children: [
                metricCard(
                  'Total Energy',
                  '${totalEnergy.toStringAsFixed(2)} kWh',
                ),
                metricCard(
                  'Average / $intervalName',
                  '${averageEnergy.toStringAsFixed(2)} kWh',
                ),
                metricCard(
                  'Highest Usage',
                  '${highestEnergy.toStringAsFixed(2)} kWh',
                ),
                metricCard(
                  'Lowest Usage',
                  '${lowestEnergy.toStringAsFixed(2)} kWh',
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$available of ${energyUsage.length} '
            '$intervalName intervals have valid measurements.',
            style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
          ),
          if (hasMissingRecords) ...[
            const SizedBox(height: 8),
            const Text(
              'Totals and averages use only complete, '
              'available intervals. Missing or incomplete '
              'records are excluded.',
              style: TextStyle(fontSize: 12, color: Colors.deepOrange),
            ),
          ],
        ],
      ),
    );
  }

  // Build separate line segments so missing readings
  // are not connected by artificial lines.
  List<LineChartBarData> buildChartLines() {
    final segments = <LineChartBarData>[];
    var current = <FlSpot>[];

    void addSegment() {
      if (current.isEmpty) return;

      segments.add(
        LineChartBarData(
          spots: current,
          isCurved: false,
          color: context.ecoGreenColor,
          barWidth: 3,
          dotData: const FlDotData(show: true),
          belowBarData: BarAreaData(show: false),
        ),
      );

      current = <FlSpot>[];
    }

    for (int i = 0; i < energyUsage.length; i++) {
      final value = energyUsage[i];

      if (value == null) {
        addSegment();
      } else {
        current.add(FlSpot(i.toDouble(), value));
      }
    }

    addSegment();
    return segments;
  }

  Widget buildChart() {
    final labelStep = selectedPeriod == '30 Days'
        ? 5
        : selectedPeriod == '24 Hours'
        ? 4
        : 1;

    return section(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Consumption Over Time',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Historical electricity consumption for '
            'the selected period.',
            style: TextStyle(fontSize: 14, color: Colors.blueGrey),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            height: 260,
            padding: const EdgeInsets.fromLTRB(8, 18, 18, 8),
            decoration: BoxDecoration(
              color: context.themed(
                const Color(0xFFF7FAF7),
                const Color(0xFF1A211A),
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: context.themed(Colors.grey.shade300, Colors.white24),
              ),
            ),
            child: validValues.isEmpty
                ? const Center(child: Text('No valid readings available'))
                : LineChart(
                    LineChartData(
                      minX: 0,
                      maxX: energyUsage.length > 1
                          ? (energyUsage.length - 1).toDouble()
                          : 1,
                      minY: 0,
                      maxY: highestEnergy > 0 ? highestEnergy * 1.2 : 1,
                      gridData: const FlGridData(show: true),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            interval: 1,
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();

                              if (index < 0 ||
                                  index >= timeLabels.length ||
                                  value != index.toDouble() ||
                                  index % labelStep != 0) {
                                return const SizedBox.shrink();
                              }

                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  timeLabels[index],
                                  style: const TextStyle(fontSize: 10),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      lineBarsData: buildChartLines(),
                    ),
                  ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Chart values are retrieved from the historical '
            'UCI electricity dataset.',
            style: TextStyle(fontSize: 12, color: Colors.blueGrey),
          ),
        ],
      ),
    );
  }

  Widget buildReadings() {
    return section(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Historical Readings',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Recorded energy for each available interval.',
            style: TextStyle(fontSize: 14, color: Colors.blueGrey),
          ),
          const SizedBox(height: 20),
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Time',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text(
                'Energy (kWh)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const Divider(height: 25),
          for (int i = 0; i < energyUsage.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(child: Text(timeLabels[i])),
                  Text(
                    energyUsage[i] == null
                        ? 'Unavailable'
                        : '${energyUsage[i]!.toStringAsFixed(2)} kWh'
                              '${completeRecords[i] ? '' : ' (Partial)'}',
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        backgroundColor: context.backgroundColor,
        title: Text(
          'Usage History',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 30,
            color: context.textColor,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text(
                'Explore your household electricity usage '
                'over time.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.blueGrey),
              ),
            ),
            const SizedBox(height: 20),

            section(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Historical Time Range',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Select a period to view past '
                    'electricity usage.',
                    style: TextStyle(fontSize: 14, color: Colors.blueGrey),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      for (final period in [
                        '1 Hour',
                        '24 Hours',
                        '7 Days',
                        '30 Days',
                      ])
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: OutlinedButton(
                              onPressed: isLoading
                                  ? null
                                  : () => changePeriod(period),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: selectedPeriod == period
                                    ? ecoGreen
                                    : context.cardColor,
                                foregroundColor: selectedPeriod == period
                                    ? Colors.white
                                    : context.textColor,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                  vertical: 12,
                                ),
                                minimumSize: const Size(0, 44),
                                side: BorderSide(color: context.ecoGreenColor),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  period,
                                  maxLines: 1,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  InkWell(
                    onTap: isLoading ? null : chooseDate,
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_month,
                          color: context.ecoGreenColor,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          formatDate(selectedDate),
                          style: const TextStyle(fontSize: 15),
                        ),
                        Icon(
                          Icons.arrow_drop_down,
                          color: context.ecoGreenColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            if (isLoading)
              Center(
                child: CircularProgressIndicator(color: context.ecoGreenColor),
              ),

            if (errorMessage != null) ...[
              section(
                Column(
                  children: [
                    Text(
                      errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: loadHistory,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ],

            if (!isLoading &&
                errorMessage == null &&
                energyUsage.isNotEmpty) ...[
              buildSummary(),
              const SizedBox(height: 20),
              buildChart(),
              const SizedBox(height: 20),
              buildReadings(),
            ],

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}
