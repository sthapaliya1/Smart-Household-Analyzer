import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class UsageHistoryScreen extends StatefulWidget {
  const UsageHistoryScreen({super.key});

  @override
  State<UsageHistoryScreen> createState() => _UsageHistoryScreenState();
}

class _UsageHistoryScreenState extends State<UsageHistoryScreen> {
  DateTime selectedDate = DateTime(2006, 12, 17);

  String selectedPeriod = '24 Hours';

  List<double> get energyUsage {
    switch (selectedPeriod) {
      case '1 Hour':
        return [0.02, 0.03, 0.04, 0.02, 0.05, 0.03];

      case '24 Hours':
        return [1.2, 1.5, 1.1, 2.3, 2.8, 1.9, 3.2, 2.5, 1.8, 2.1, 2.4, 1.6];

      case '7 Days':
        return [25.2, 27.8, 24.5, 29.1, 31.2, 28.4, 26.3];

      case '30 Days':
        return [
          25,
          27,
          24,
          29,
          31,
          28,
          26,
          30,
          29,
          25,
          24,
          27,
          32,
          30,
          28,
          26,
          25,
          29,
          31,
          27,
          28,
          30,
          26,
          25,
          29,
          32,
          28,
          27,
          30,
          26,
        ];

      default:
        return [];
    }
  }

  double get totalEnergy {
    double total = 0.0;

    for (double energy in energyUsage) {
      total += energy;
    }

    return total;
  }

  double get averageEnergy {
    if (energyUsage.isEmpty) return 0.0;

    return totalEnergy / energyUsage.length;
  }

  double get highestEnergy {
    if (energyUsage.isEmpty) return 0.0;

    double highest = energyUsage[0];

    for (double energy in energyUsage) {
      if (energy > highest) {
        highest = energy;
      }
    }

    return highest;
  }

  double get lowestEnergy {
    if (energyUsage.isEmpty) return 0.0;

    double lowest = energyUsage[0];

    for (double energy in energyUsage) {
      if (energy < lowest) {
        lowest = energy;
      }
    }

    return lowest;
  }

  String getTimeLabel(int index) {
    switch (selectedPeriod) {
      case '1 Hour':
        return '${index * 10} min';

      case '24 Hours':
        return '${(index * 2).toString().padLeft(2, '0')}:00';

      case '7 Days':
        return 'Day ${index + 1}';

      case '30 Days':
        return 'Day ${index + 1}';

      default:
        return '';
    }
  }

  // Date picker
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
      });
    }
  }

  String formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'Usage History',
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
                'Explore your household electricity usage over time.',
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
                    'Historical Time Range',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Select a period to view past electricity usage.',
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
                              onPressed: () {
                                setState(() {
                                  selectedPeriod = period;
                                });
                              },

                              style: OutlinedButton.styleFrom(
                                backgroundColor: selectedPeriod == period
                                    ? const Color(0xFF09510A)
                                    : Colors.white,

                                foregroundColor: selectedPeriod == period
                                    ? Colors.white
                                    : Colors.black,

                                padding: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                  vertical: 12,
                                ),

                                minimumSize: const Size(0, 44),

                                side: const BorderSide(
                                  color: Color(0xFF09510A),
                                ),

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
                    onTap: chooseDate,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_month,
                          color: Color(0xFF09510A),
                        ),

                        const SizedBox(width: 10),

                        Flexible(
                          child: Text(
                            formatDate(selectedDate),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 15),
                          ),
                        ),

                        const Icon(
                          Icons.arrow_drop_down,
                          color: Color(0xFF09510A),
                        ),
                      ],
                    ),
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
                    'Energy Summary',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Overview of electricity consumption.',
                    style: TextStyle(fontSize: 14, color: Colors.blueGrey),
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
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 15,
                          mainAxisExtent: 84,
                        ),

                    children: [
                      for (final item in [
                        [
                          'Total Energy',
                          '${totalEnergy.toStringAsFixed(2)} kWh',
                        ],
                        [
                          'Average Usage',
                          '${averageEnergy.toStringAsFixed(2)} kWh',
                        ],
                        [
                          'Highest Usage',
                          '${highestEnergy.toStringAsFixed(2)} kWh',
                        ],
                        [
                          'Lowest Usage',
                          '${lowestEnergy.toStringAsFixed(2)} kWh',
                        ],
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
                                    fontSize: 13,
                                    color: Colors.blueGrey,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  item[1],
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Sample values for UI demonstration.',
                    style: TextStyle(fontSize: 12, color: Colors.blueGrey),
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
                    'Consumption Over Time',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Electricity consumption trends for the selected period.',
                    style: TextStyle(fontSize: 14, color: Colors.blueGrey),
                  ),

                  const SizedBox(height: 20),

                  Container(
                    width: double.infinity,
                    height: 260,
                    padding: const EdgeInsets.fromLTRB(8, 18, 18, 8),

                    decoration: BoxDecoration(
                      color: const Color(0xFFF7FAF7),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),

                    child: LineChart(
                      LineChartData(
                        minX: 0,
                        maxX: (energyUsage.length - 1).toDouble(),
                        minY: 0,
                        maxY: highestEnergy * 1.2,

                        gridData: const FlGridData(show: true),

                        borderData: FlBorderData(show: false),

                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),

                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),

                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              interval: 1,

                              getTitlesWidget: (value, meta) {
                                int index = value.toInt();

                                if (value != index.toDouble() ||
                                    index < 0 ||
                                    index >= energyUsage.length) {
                                  return const SizedBox.shrink();
                                }

                                if (selectedPeriod == '30 Days' &&
                                    index % 5 != 0) {
                                  return const SizedBox.shrink();
                                }

                                if (selectedPeriod == '24 Hours' &&
                                    index % 2 != 0) {
                                  return const SizedBox.shrink();
                                }

                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),

                                  child: Text(
                                    getTimeLabel(index),
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                );
                              },
                            ),
                          ),

                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 35,
                            ),
                          ),
                        ),

                        lineBarsData: [
                          LineChartBarData(
                            spots: [
                              for (int i = 0; i < energyUsage.length; i++)
                                FlSpot(i.toDouble(), energyUsage[i]),
                            ],

                            isCurved: true,
                            color: const Color(0xFF09510A),
                            barWidth: 3,

                            dotData: FlDotData(
                              show: selectedPeriod != '30 Days',
                            ),

                            belowBarData: BarAreaData(
                              show: true,
                              color: const Color(
                                0xFF09510A,
                              ).withValues(alpha: 0.10),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Demo energy consumption values. Actual historical '
                    'data will be connected later.',
                    style: TextStyle(fontSize: 12, color: Colors.blueGrey),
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
                    'Historical Readings',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'View electricity readings for the selected period.',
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

                      Flexible(
                        child: Text(
                          'Energy (kWh)',
                          textAlign: TextAlign.end,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),

                  const Divider(height: 25),

                  for (int i = 0; i < energyUsage.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),

                      child: Row(
                        children: [
                          Expanded(child: Text(getTimeLabel(i))),

                          Flexible(
                            child: Text(
                              '${energyUsage[i].toStringAsFixed(2)} kWh',
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 12),

                  const Text(
                    'Sample readings only. Historical data will be connected later.',
                    style: TextStyle(fontSize: 12, color: Colors.blueGrey),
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
