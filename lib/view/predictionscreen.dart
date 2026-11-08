import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class PredictionScreen extends StatefulWidget {
  const PredictionScreen({super.key});

  @override
  State<PredictionScreen> createState() => _EnergyPredictionsScreenState();
}

class _EnergyPredictionsScreenState extends State<PredictionScreen> {
  static const Color ecoGreen = Color(0xFF09510A);

  DateTime selectedDate = DateTime(2006, 12, 17);

  String selectedHorizon = '24 Hours';

  bool showPrediction = false;

  final List<double> hourPreview = [0.24, 0.27, 0.22, 0.31];

  final List<double> dayPreview = [2.2, 2.1, 3.1, 4.1, 3.6, 4.0, 5.5, 3.8];

  final List<double> weekPreview = [26, 29, 25, 34, 31, 36, 28];

  final List<double> monthPreview = [
    27,
    30,
    25,
    32,
    29,
    34,
    31,
    28,
    26,
    35,
    33,
    29,
    27,
    32,
    36,
    30,
    28,
    31,
    34,
    29,
    26,
    33,
    37,
    30,
    28,
    32,
    35,
    29,
    31,
    27,
  ];

  Future<void> chooseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2006, 12, 16),
      lastDate: DateTime(2010, 11, 26),
    );

    if (picked != null && mounted) {
      setState(() {
        selectedDate = picked;
        showPrediction = false;
      });
    }
  }

  String formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    // Choose sample data based on selected forecast period.
    List<double> values;
    List<String> labels;
    String interval;

    if (selectedHorizon == '1 Hour') {
      values = hourPreview;
      labels = ['00m', '15m', '30m', '45m'];
      interval = '15-minute';
    } else if (selectedHorizon == '24 Hours') {
      values = dayPreview;
      labels = ['00', '03', '06', '09', '12', '15', '18', '21'];
      interval = '3-hour';
    } else if (selectedHorizon == '7 Days') {
      values = weekPreview;
      labels = ['D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7'];
      interval = 'daily';
    } else {
      values = monthPreview;
      labels = List.generate(30, (index) => 'D${index + 1}');
      interval = 'daily';
    }

    final double total = values.reduce((a, b) => a + b);

    final double average = total / values.length;

    final double highest = values.reduce((a, b) => a > b ? a : b);

    final int peakIndex = values.indexOf(highest);

    final double maxY = highest * 1.25;

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'Energy Predictions',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 24,
            color: Colors.black,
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
                'Explore future household energy usage '
                'with an LSTM forecast preview.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.blueGrey),
              ),
            ),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Forecast Settings',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Select a historical reference date '
                    'and forecast period.',
                    style: TextStyle(fontSize: 14, color: Colors.blueGrey),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Historical Reference Date',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                  ),

                  const SizedBox(height: 10),

                  OutlinedButton.icon(
                    onPressed: chooseDate,
                    icon: const Icon(Icons.calendar_month, color: ecoGreen),
                    label: Text(
                      formatDate(selectedDate),
                      style: const TextStyle(color: Colors.black),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Forecast Horizon',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                  ),

                  const SizedBox(height: 10),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final option in [
                        '1 Hour',
                        '24 Hours',
                        '7 Days',
                        '30 Days',
                      ])
                        ChoiceChip(
                          label: Text(option),
                          selected: selectedHorizon == option,
                          selectedColor: const Color(0xFFDCEEDC),

                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                selectedHorizon = option;
                                showPrediction = false;
                              });
                            }
                          },
                        ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F8F2),
                      borderRadius: BorderRadius.circular(10),
                    ),

                    child: Text(
                      'Selected horizon: Next $selectedHorizon. '
                      'The trained LSTM will need to support '
                      'this forecasting interval.',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          showPrediction = true;
                        });
                      },
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Preview Prediction'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ecoGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'UI preview only. No LSTM model '
                    'or dataset is connected yet.',
                    style: TextStyle(fontSize: 12, color: Colors.blueGrey),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            if (showPrediction) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Forecast Summary',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Sample energy estimates for '
                      'the next $selectedHorizon.',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.blueGrey,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Fixed tile height instead of an aspect ratio, so tiles
                    // don't get too short to hold their text on narrow phones.
                    GridView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            mainAxisExtent: 84,
                          ),

                      children: [
                        for (final item in [
                          ['Preview Total', '${total.toStringAsFixed(2)} kWh'],
                          [
                            'Average / Interval',
                            '${average.toStringAsFixed(2)} kWh',
                          ],
                          ['Peak Interval', labels[peakIndex]],
                          ['Model Status', 'Not connected'],
                        ])
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF2F8F2),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey.shade300),
                            ),

                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    item[0],
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.blueGrey,
                                    ),
                                  ),

                                  const SizedBox(height: 6),

                                  Text(
                                    item[1],
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Predicted Energy Consumption',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Sample $interval energy totals (kWh) '
                      'for the next $selectedHorizon.',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.blueGrey,
                      ),
                    ),

                    const SizedBox(height: 25),

                    Container(
                      width: double.infinity,
                      height: 270,
                      padding: const EdgeInsets.fromLTRB(8, 20, 18, 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7FAF7),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade300),
                      ),

                      child: LineChart(
                        LineChartData(
                          minX: 0,
                          maxX: (values.length - 1).toDouble(),
                          minY: 0,
                          maxY: maxY,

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
                                reservedSize: 38,
                              ),
                            ),

                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 30,
                                interval: selectedHorizon == '30 Days' ? 5 : 1,

                                getTitlesWidget: (value, meta) {
                                  final index = value.toInt();

                                  if (index < 0 ||
                                      index >= labels.length ||
                                      value != index.toDouble()) {
                                    return const SizedBox.shrink();
                                  }

                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      labels[index],
                                      style: const TextStyle(fontSize: 10),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),

                          lineBarsData: [
                            LineChartBarData(
                              spots: [
                                for (int i = 0; i < values.length; i++)
                                  FlSpot(i.toDouble(), values[i]),
                              ],

                              isCurved: true,
                              color: ecoGreen,
                              barWidth: 3,

                              dotData: FlDotData(show: values.length <= 8),

                              belowBarData: BarAreaData(
                                show: true,
                                color: ecoGreen.withValues(alpha: 0.10),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Illustrative sample values — not actual '
                      'LSTM predictions. Real forecasts will '
                      'come from the trained model.',
                      style: TextStyle(fontSize: 12, color: Colors.blueGrey),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'About the Prediction Model',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 16),

                  const Row(
                    children: [
                      Icon(Icons.psychology, color: ecoGreen, size: 28),

                      SizedBox(width: 10),

                      Expanded(
                        child: Text(
                          'Long Short-Term Memory (LSTM)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'An LSTM can learn patterns in household '
                    'electricity measurements and estimate '
                    'future energy usage.',
                    style: TextStyle(fontSize: 14, height: 1.5),
                  ),

                  const SizedBox(height: 15),

                  const Divider(),

                  const Text(
                    'Dataset: UCI Individual Household '
                    'Electric Power Consumption',
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Forecast options: 1 hour, 24 hours, '
                    '7 days, 30 days',
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Model status: Awaiting training '
                    'and integration',
                    style: TextStyle(color: Colors.blueGrey),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}
