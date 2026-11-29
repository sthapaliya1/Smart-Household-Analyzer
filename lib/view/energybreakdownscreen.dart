import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../services/historical_data_service.dart';
import 'app_theme.dart';

class Energybreakdownscreen extends StatefulWidget {
  const Energybreakdownscreen({super.key});

  @override
  State<Energybreakdownscreen> createState() => _EnergyBreakdownScreenState();
}

class _EnergyBreakdownScreenState extends State<Energybreakdownscreen> {
  // Historical date selection
  DateTime selectedDate = DateTime(2006, 12, 17);

  bool dateInitialized = false;
  bool isDateManuallyChanged = false;

  // Loading and API data
  bool isLoading = false;
  String? errorMessage;

  Map<String, dynamic>? energyData;

  int requestNumber = 0;

  // Date comparison
  DateTime? firstComparisonDate;
  DateTime? secondComparisonDate;

  bool isComparing = false;
  bool showComparisonResult = false;

  String? comparisonError;

  Map<String, dynamic>? firstComparisonData;
  Map<String, dynamic>? secondComparisonData;

  // Selected category
  int selectedCategoryIndex = 0;

  // Category names matching FastAPI
  final List<String> categoryNames = [
    'Kitchen',
    'Laundry & Utility',
    'Water Heating & AC',
    'Other / Unmetered',
  ];

  final List<Color> categoryColors = [
    Colors.orange,
    Colors.green,
    Colors.blue,
    Colors.purple,
  ];

  // API address for local development
  static String get apiBaseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }

    return 'http://127.0.0.1:8000';
  }

  late final HistoricalDataService historicalService = HistoricalDataService(
    baseUrl: apiBaseUrl,
  );

  // Receive selected date from Dashboard if provided.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!dateInitialized) {
      final arguments = ModalRoute.of(context)?.settings.arguments;

      if (arguments is DateTime) {
        selectedDate = arguments;
      }

      dateInitialized = true;

      // Load initial historical data after first frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          loadEnergyData();
        }
      });
    }
  }

  // Format for FastAPI: YYYY-MM-DD
  String formatApiDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  // Format for display: MM/DD/YYYY
  String formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }

  // Safely convert API numbers
  double getNumber(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return 0.0;
  }

  // Retrieve historical data for selected date
  Future<void> loadEnergyData() async {
    final currentRequest = ++requestNumber;
    final dateToLoad = selectedDate;

    setState(() {
      isLoading = true;
      errorMessage = null;
      energyData = null;
    });

    try {
      final result = await historicalService.getDailySummary(
        formatApiDate(dateToLoad),
      );

      if (!mounted || currentRequest != requestNumber) {
        return;
      }

      setState(() {
        energyData = result;
        selectedCategoryIndex = 0;
      });
    } catch (error) {
      if (!mounted || currentRequest != requestNumber) {
        return;
      }

      setState(() {
        errorMessage = error.toString();
      });
    } finally {
      if (mounted && currentRequest == requestNumber) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Choose date for the main energy breakdown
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
        isDateManuallyChanged = true;
        showComparisonResult = false;
      });

      await loadEnergyData();
    }
  }

  // Select the first comparison date
  Future<void> chooseFirstComparisonDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: firstComparisonDate ?? selectedDate,
      firstDate: DateTime(2006, 12, 16),
      lastDate: DateTime(2010, 11, 26),
    );

    if (picked != null && mounted) {
      setState(() {
        firstComparisonDate = picked;
        showComparisonResult = false;
        comparisonError = null;
        firstComparisonData = null;
        secondComparisonData = null;
      });
    }
  }

  // Select the second comparison date
  Future<void> chooseSecondComparisonDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: secondComparisonDate ?? selectedDate,
      firstDate: DateTime(2006, 12, 16),
      lastDate: DateTime(2010, 11, 26),
    );

    if (picked != null && mounted) {
      setState(() {
        secondComparisonDate = picked;
        showComparisonResult = false;
        comparisonError = null;
        firstComparisonData = null;
        secondComparisonData = null;
      });
    }
  }

  // Retrieve real data for both comparison dates
  Future<void> compareEnergyUsage() async {
    if (isComparing) return;

    if (secondComparisonDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a second comparison date.'),
        ),
      );

      return;
    }

    final date1 = firstComparisonDate ?? selectedDate;
    final date2 = secondComparisonDate!;

    setState(() {
      isComparing = true;
      showComparisonResult = false;
      comparisonError = null;
      firstComparisonData = null;
      secondComparisonData = null;
    });

    try {
      final results = await Future.wait([
        historicalService.getDailySummary(formatApiDate(date1)),
        historicalService.getDailySummary(formatApiDate(date2)),
      ]);

      if (!mounted) return;

      setState(() {
        firstComparisonData = results[0];
        secondComparisonData = results[1];
        showComparisonResult = true;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        comparisonError = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          isComparing = false;
        });
      }
    }
  }

  // Reusable section container
  Widget buildSection({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(20),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.borderColor),
      ),
      child: child,
    );
  }

  // Reusable notice for partial or missing data
  Widget buildNotice(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.themed(const Color(0xFFFFF7E8), const Color(0xFF3A2F1A)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        message,
        style: TextStyle(fontSize: 13, color: context.softTextColor),
      ),
    );
  }

  // The original donut chart, now using real measurements
  Widget buildDonutChart(List<double> values, double totalEnergy) {
    return SizedBox(
      width: 240,
      height: 240,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            painter: EnergyDonutPainter(values: values, colors: categoryColors),
            child: const SizedBox.expand(),
          ),

          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                totalEnergy.toStringAsFixed(2),
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const Text(
                'kWh Total',
                style: TextStyle(fontSize: 12, color: Colors.blueGrey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Legend beside or below the donut
  Widget buildCategoryLegend(List<double> values, double totalEnergy) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int index = 0; index < categoryNames.length; index++) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 11,
                height: 11,
                margin: const EdgeInsets.only(top: 3),
                decoration: BoxDecoration(
                  color: categoryColors[index],
                  shape: BoxShape.circle,
                ),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      categoryNames[index],
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      '${values[index].toStringAsFixed(2)} kWh',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.blueGrey,
                      ),
                    ),

                    Text(
                      totalEnergy > 0
                          ? '${(values[index] / totalEnergy * 100).toStringAsFixed(1)}%'
                          : '0.0%',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.blueGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),
        ],
      ],
    );
  }

  // Actual two-date consumption bar chart
  Widget buildComparisonChart() {
    final first = firstComparisonData!;
    final second = secondComparisonData!;

    final date1Usage = getNumber(first['total_energy_kwh']);

    final date2Usage = getNumber(second['total_energy_kwh']);

    final maxUsage = math.max(date1Usage, date2Usage);

    final difference = (date1Usage - date2Usage).abs();

    final firstComplete = first['is_complete'] == true;

    final secondComplete = second['is_complete'] == true;

    final isFullyComparable = firstComplete && secondComplete;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),

        const Text(
          'Comparison Results',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 12),

        Text('Date 1: ${first['date']}'),

        const SizedBox(height: 8),

        Text('Date 2: ${second['date']}'),

        const SizedBox(height: 20),

        const Text(
          'Daily Energy Comparison',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 8),

        const Text(
          'Recorded electricity consumption (kWh).',
          style: TextStyle(fontSize: 13, color: Colors.blueGrey),
        ),

        const SizedBox(height: 20),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: context.themed(
              const Color(0xFFFAFBFA),
              const Color(0xFF262626),
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: context.themed(Colors.grey.shade300, Colors.white24),
            ),
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Energy Consumption (kWh)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 30),

              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (int index = 0; index < 2; index++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),

                        child: Column(
                          children: [
                            Text(
                              '${(index == 0 ? date1Usage : date2Usage).toStringAsFixed(2)} kWh',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 12),

                            SizedBox(
                              height: 180,
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: maxUsage > 0
                                      ? ((index == 0
                                                    ? date1Usage
                                                    : date2Usage) /
                                                maxUsage)
                                            .clamp(0.0, 1.0)
                                      : 0.0,
                                  widthFactor: 0.6,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: index == 0
                                          ? context.ecoGreenColor
                                          : Colors.blue,
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const Divider(height: 2, thickness: 1),

                            const SizedBox(height: 12),

                            Text(
                              index == 0 ? 'Date 1' : 'Date 2',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 24),

              Text(
                'Difference: ${difference.toStringAsFixed(2)} kWh',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              if (isFullyComparable)
                Text(
                  date1Usage > date2Usage
                      ? 'Date 1 consumed more electricity.'
                      : date2Usage > date1Usage
                      ? 'Date 2 consumed more electricity.'
                      : 'Both dates have equal consumption.',
                  style: const TextStyle(fontSize: 13, color: Colors.blueGrey),
                )
              else
                buildNotice(
                  'At least one date has incomplete hourly '
                  'measurements. The values shown are partial '
                  'totals and should not be interpreted as '
                  'complete-day comparisons.',
                ),
            ],
          ),
        ),
      ],
    );
  }

  // Tappable category insights
  Widget buildCategoryInsights(List<double> values, double totalEnergy) {
    final selectedValue = values[selectedCategoryIndex];

    final percentage = totalEnergy > 0
        ? selectedValue / totalEnergy * 100
        : 0.0;

    return buildSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Category Insights',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          const Text(
            'Tap a category to explore its consumption.',
            style: TextStyle(fontSize: 14, color: Colors.blueGrey),
          ),

          const SizedBox(height: 16),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 2.0,

            children: [
              for (int index = 0; index < categoryNames.length; index++)
                GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedCategoryIndex = index;
                    });
                  },

                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: selectedCategoryIndex == index
                          ? context.themed(
                              const Color(0xFFE8F3E8),
                              const Color(0xFF213A23),
                            )
                          : context.cardColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selectedCategoryIndex == index
                            ? context.ecoGreenColor
                            : context.borderColor,
                      ),
                    ),

                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          categoryNames[index],
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 6),

                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${values[index].toStringAsFixed(2)} kWh',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 20),

          Text(
            categoryNames[selectedCategoryIndex],
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Text(
            '${selectedValue.toStringAsFixed(2)} kWh '
            '(${percentage.toStringAsFixed(1)}% '
            'of recorded consumption)',
            style: const TextStyle(fontSize: 14),
          ),

          const SizedBox(height: 8),

          const Text(
            'Categories use historical UCI sub-metering '
            'measurements. Other / Unmetered represents '
            'usage not assigned to the three sub-meters.',
            style: TextStyle(fontSize: 12, color: Colors.blueGrey),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = energyData;

    final totalEnergy = getNumber(data?['total_energy_kwh']);

    final validHours = (data?['valid_hours'] as num?)?.toInt() ?? 0;

    final dayComplete = data?['is_complete'] == true;

    final breakdownComplete = data?['breakdown_complete'] == true;

    final categoryMap =
        (data?['categories_kwh'] as Map?)?.cast<String, dynamic>() ??
        <String, dynamic>{};

    final categoryUsage = [
      for (final name in categoryNames) getNumber(categoryMap[name]),
    ];

    return Scaffold(
      backgroundColor: context.backgroundColor,

      appBar: AppBar(
        backgroundColor: context.backgroundColor,
        title: Text(
          'Energy Breakdown',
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
                'Explore your household electricity '
                'consumption in detail.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.blueGrey),
              ),
            ),

            const SizedBox(height: 20),

            // Selected historical date
            buildSection(
              padding: const EdgeInsets.all(16),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Selected Date',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      InkWell(
                        onTap: isLoading ? null : chooseDate,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.calendar_month,
                              color: context.ecoGreenColor,
                            ),

                            const SizedBox(width: 6),

                            Text(
                              formatDate(selectedDate),
                              style: TextStyle(
                                color: context.ecoGreenColor,
                                fontWeight: FontWeight.w500,
                              ),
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

                  if (!isDateManuallyChanged) ...[
                    const SizedBox(height: 8),

                    const Text(
                      'Uses Dashboard date when provided.',
                      style: TextStyle(fontSize: 13, color: Colors.blueGrey),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 20),

            if (isLoading) ...[
              Center(
                child: CircularProgressIndicator(color: context.ecoGreenColor),
              ),

              const SizedBox(height: 20),
            ],

            if (errorMessage != null) ...[
              buildNotice(errorMessage!),

              const SizedBox(height: 12),

              OutlinedButton(
                onPressed: loadEnergyData,
                child: const Text('Retry'),
              ),

              const SizedBox(height: 20),
            ],

            if (data != null) ...[
              if (!dayComplete) ...[
                buildNotice(
                  'Partial historical data: $validHours of '
                  '24 hours have valid readings. '
                  'Totals exclude missing hours.',
                ),

                const SizedBox(height: 20),
              ],

              // Consumption Distribution
              buildSection(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Consumption Distribution',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Electricity consumption by category '
                      'for ${formatDate(selectedDate)}.',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.blueGrey,
                      ),
                    ),

                    const SizedBox(height: 20),

                    if (!breakdownComplete)
                      buildNotice(
                        'A complete category distribution '
                        'cannot be calculated because '
                        'some sub-metering readings are missing.',
                      )
                    else
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final chart = buildDonutChart(
                            categoryUsage,
                            totalEnergy,
                          );

                          final legend = buildCategoryLegend(
                            categoryUsage,
                            totalEnergy,
                          );

                          if (constraints.maxWidth < 620) {
                            return Column(
                              children: [
                                chart,

                                const SizedBox(height: 20),

                                legend,
                              ],
                            );
                          }

                          return Row(
                            children: [
                              chart,

                              const SizedBox(width: 24),

                              Expanded(child: legend),
                            ],
                          );
                        },
                      ),

                    const SizedBox(height: 12),

                    Text(
                      'Data source: UCI household electricity '
                      'measurements, ${formatDate(selectedDate)}.',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.blueGrey,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],

            // Comparison of two historical dates
            buildSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Comparison of Two Dates',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Choose two historical dates to '
                    'compare electricity consumption.',
                    style: TextStyle(fontSize: 14, color: Colors.blueGrey),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: isComparing
                              ? null
                              : chooseFirstComparisonDate,

                          child: Text(
                            'Date 1\n'
                            '${formatDate(firstComparisonDate ?? selectedDate)}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: OutlinedButton(
                          onPressed: isComparing
                              ? null
                              : chooseSecondComparisonDate,

                          child: Text(
                            secondComparisonDate == null
                                ? 'Date 2\nChoose Date'
                                : 'Date 2\n'
                                      '${formatDate(secondComparisonDate!)}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isComparing ? null : compareEnergyUsage,

                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 3, 63, 112),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),

                      child: Text(
                        isComparing ? 'Comparing...' : 'Compare Energy Usage',
                      ),
                    ),
                  ),

                  if (isComparing) ...[
                    const SizedBox(height: 20),

                    Center(
                      child: CircularProgressIndicator(
                        color: context.ecoGreenColor,
                      ),
                    ),
                  ],

                  if (comparisonError != null) ...[
                    const SizedBox(height: 16),

                    buildNotice(comparisonError!),
                  ],

                  if (showComparisonResult &&
                      firstComparisonData != null &&
                      secondComparisonData != null) ...[
                    const SizedBox(height: 20),

                    buildComparisonChart(),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Category insights
            if (data != null && breakdownComplete)
              buildCategoryInsights(categoryUsage, totalEnergy),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}

// Custom donut chart painter
class EnergyDonutPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;

  EnergyDonutPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold(0.0, (sum, value) => sum + value);

    if (total <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);

    final radius = math.min(size.width, size.height) / 2 - 18;

    final rect = Rect.fromCircle(center: center, radius: radius);

    double startAngle = -math.pi / 2;

    for (int index = 0; index < values.length; index++) {
      final sweepAngle = (values[index] / total) * 2 * math.pi;

      final paint = Paint()
        ..color = colors[index]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18;

      canvas.drawArc(rect, startAngle, sweepAngle, false, paint);

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant EnergyDonutPainter oldDelegate) {
    return !listEquals(values, oldDelegate.values) ||
        !listEquals(colors, oldDelegate.colors);
  }
}
