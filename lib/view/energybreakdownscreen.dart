import 'package:flutter/material.dart';
import 'dart:math' as math;

class Energybreakdownscreen extends StatefulWidget {
  const Energybreakdownscreen({super.key});

  @override
  State<Energybreakdownscreen> createState() => _EnergyBreakdownScreenstate();
}

class _EnergyBreakdownScreenstate extends State<Energybreakdownscreen> {
  // selected date
  DateTime selectedDate = DateTime(2006, 12, 17);
  bool dateInitialized = false;

  // tracks whether the user selected a date manually
  bool isDateManuallyChanged = false;

  // comparing dates
  DateTime? firstComparisonDate;
  DateTime? secondComparisonDate;
  bool showComparisonResult = false;
  int selectedCategoryIndex = 0;

  final List<double> categoryUsage = [2.03, 4.19, 13.34, 36.95];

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

  double get totalUsage => categoryUsage.reduce((a, b) => a + b);

  // receive dashboard date
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!dateInitialized) {
      final dashboardDate = ModalRoute.of(context)?.settings.arguments;

      if (dashboardDate is DateTime) {
        selectedDate = dashboardDate;
      }

      dateInitialized = true;
    }
  }

  String formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }

  Future<void> chooseDate() async {
    final DateTime? picked = await showDatePicker(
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
    }
  }

  Future<void> chooseFirstComparisonDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: firstComparisonDate ?? selectedDate,
      firstDate: DateTime(2006, 12, 16),
      lastDate: DateTime(2010, 11, 26),
    );

    if (picked != null && mounted) {
      setState(() {
        firstComparisonDate = picked;
        showComparisonResult = false;
      });
    }
  }

  Future<void> chooseSecondComparisonDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: secondComparisonDate ?? selectedDate,
      firstDate: DateTime(2006, 12, 16),
      lastDate: DateTime(2010, 11, 26),
    );

    if (picked != null && mounted) {
      setState(() {
        secondComparisonDate = picked;
        showComparisonResult = false;
      });
    }
  }

  // Donut chart sized to the available width.
  Widget buildDonut(double size) {
    return SizedBox(
      width: size,
      height: size,

      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            painter: EnergyDonutPainter(
              values: categoryUsage,
              colors: categoryColors,
            ),
            child: const SizedBox.expand(),
          ),

          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                totalUsage.toStringAsFixed(2),
                style: const TextStyle(
                  fontSize: 18,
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

  Widget buildLegendItem(int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(top: 3),

            decoration: BoxDecoration(
              color: categoryColors[index],
              shape: BoxShape.circle,
            ),
          ),

          const SizedBox(width: 6),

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

                const SizedBox(height: 3),

                Text(
                  '${(categoryUsage[index] / totalUsage * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Phones: donut on top, legend in two columns underneath.
  // Wider screens: donut and legend side by side.
  Widget buildDistributionChart() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;

        if (width < 480) {
          final double donutSize = math.min(width, 260);

          return Column(
            children: [
              buildDonut(donutSize),

              const SizedBox(height: 16),

              for (int row = 0; row < categoryUsage.length; row += 2)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: buildLegendItem(row)),

                    const SizedBox(width: 12),

                    Expanded(
                      child: row + 1 < categoryUsage.length
                          ? buildLegendItem(row + 1)
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
            ],
          );
        }

        final double donutSize = math.min(width * 0.5, 300);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            buildDonut(donutSize),

            const SizedBox(width: 24),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int index = 0; index < categoryUsage.length; index++)
                    buildLegendItem(index),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'Energy Breakdown',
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
                'Explore your household electricity consumption in detail.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.blueGrey),
              ),
            ),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black),
              ),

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

                      Flexible(
                        child: InkWell(
                          onTap: chooseDate,
                          borderRadius: BorderRadius.circular(8),

                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.calendar_month,
                                color: Color(0xFF09510A),
                              ),

                              const SizedBox(width: 6),

                              Flexible(
                                child: Text(
                                  formatDate(selectedDate),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF09510A),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),

                              const Icon(
                                Icons.arrow_drop_down,
                                color: Color(0xFF09510A),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),
                  if (!isDateManuallyChanged) ...[
                    const SizedBox(height: 8),

                    const Text(
                      'Uses Dashboard date unless changed here.',
                      style: TextStyle(fontSize: 13, color: Colors.blueGrey),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black, width: 1.2),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Consumption Distribution',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                  ),

                  SizedBox(height: 8),

                  Text(
                    'Electricity consumption by category.',
                    style: TextStyle(fontSize: 14, color: Colors.blueGrey),
                  ),

                  const SizedBox(height: 20),

                  buildDistributionChart(),

                  SizedBox(height: 8),

                  Text(
                    'Sample readings: December 17, 2006',
                    style: TextStyle(fontSize: 11, color: Colors.blueGrey),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20),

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
                  Text(
                    'Comparison of two dates',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                  ),

                  SizedBox(height: 8),

                  Text(
                    'Choose two historical dates to compare electricity consumption.',
                    style: TextStyle(fontSize: 14, color: Colors.blueGrey),
                  ),

                  SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: chooseFirstComparisonDate,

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
                          onPressed: chooseSecondComparisonDate,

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

                  SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,

                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 3, 63, 112),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),

                      onPressed: () {
                        if (secondComparisonDate == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please select a second date.'),
                            ),
                          );
                          return;
                        }

                        setState(() {
                          showComparisonResult = true;
                        });
                      },

                      child: const Text('Compare Energy Usage'),
                    ),
                  ),

                  if (showComparisonResult && secondComparisonDate != null) ...[
                    const SizedBox(height: 20),

                    const Divider(),

                    const Text(
                      'Comparison Results',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Date 1: '
                      '${formatDate(firstComparisonDate ?? selectedDate)}',
                    ),

                    SizedBox(height: 8),

                    Text(
                      'Date 2: '
                      '${formatDate(secondComparisonDate!)}',
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Daily Energy Comparison',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Comparison of total electricity consumption (kWh).',
                      style: TextStyle(fontSize: 13, color: Colors.blueGrey),
                    ),

                    const SizedBox(height: 25),

                    // Temporary demonstration values
                    Builder(
                      builder: (context) {
                        const double date1Usage = 56.51;
                        const double date2Usage = 43.20;

                        final double maxUsage = math.max(
                          date1Usage,
                          date2Usage,
                        );

                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAFBFA),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300),
                          ),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Energy Consumption (kWh)',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 30),

                              // Vertical bar graph
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  for (int index = 0; index < 2; index++)
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              '${(index == 0 ? date1Usage : date2Usage).toStringAsFixed(2)} kWh',
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),

                                            const SizedBox(height: 12),

                                            SizedBox(
                                              height: 200,
                                              child: Align(
                                                alignment:
                                                    Alignment.bottomCenter,
                                                child: FractionallySizedBox(
                                                  heightFactor: maxUsage > 0
                                                      ? (index == 0
                                                                ? date1Usage
                                                                : date2Usage) /
                                                            maxUsage
                                                      : 0.0,
                                                  widthFactor: 0.6,
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      color: index == 0
                                                          ? const Color(
                                                              0xFF09510A,
                                                            )
                                                          : Colors.blue,
                                                      borderRadius:
                                                          const BorderRadius.vertical(
                                                            top:
                                                                Radius.circular(
                                                                  8,
                                                                ),
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),

                                            const Divider(
                                              height: 2,
                                              thickness: 1,
                                            ),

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
                                'Difference: ${(date1Usage - date2Usage).abs().toStringAsFixed(2)} kWh',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 8),

                              const Text(
                                'Demo values only. Actual results will appear after connecting the historical dataset.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.blueGrey,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),

            SizedBox(height: 20),

            // category insights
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
                  Text(
                    'Category Insights',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                  ),

                  SizedBox(height: 8),

                  Text(
                    'Tap a category to explore its consumption.',
                    style: TextStyle(fontSize: 14, color: Colors.blueGrey),
                  ),

                  SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: GridView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            mainAxisExtent: 96,
                          ),

                      children: [
                        for (
                          int index = 0;
                          index < categoryNames.length;
                          index++
                        )
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedCategoryIndex = index;
                              });
                            },

                            child: Container(
                              margin: const EdgeInsets.all(4),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: selectedCategoryIndex == index
                                    ? const Color(0xFFE8F3E8)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: selectedCategoryIndex == index
                                      ? const Color(0xFF09510A)
                                      : Colors.black,
                                ),
                              ),

                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: Text(
                                      categoryNames[index],
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 3),

                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '${categoryUsage[index].toStringAsFixed(2)} kWh',
                                      style: const TextStyle(
                                        fontSize: 14,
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
                  ),

                  SizedBox(height: 20),

                  Text(
                    categoryNames[selectedCategoryIndex],
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 8),

                  Text(
                    '${categoryUsage[selectedCategoryIndex].toStringAsFixed(2)} kWh '
                    '(${(categoryUsage[selectedCategoryIndex] / totalUsage * 100).toStringAsFixed(1)}% of total consumption)',
                    style: const TextStyle(fontSize: 14),
                  ),

                  SizedBox(height: 8),

                  Text(
                    'Category values are based on sample readings '
                    'for December 17, 2006.',
                    style: TextStyle(fontSize: 12, color: Colors.blueGrey),
                  ),
                ],
              ),
            ),

            SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}

class EnergyDonutPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;

  EnergyDonutPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final double total = values.fold(0.0, (sum, value) => sum + value);

    if (total <= 0) return;

    final Offset center = Offset(size.width / 2, size.height / 2);

    final double radius = math.min(size.width, size.height) / 2 - 18;

    final Rect rect = Rect.fromCircle(center: center, radius: radius);

    double startAngle = -math.pi / 2;

    for (int i = 0; i < values.length; i++) {
      final double sweepAngle = (values[i] / total) * 2 * math.pi;

      final Paint paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18;

      canvas.drawArc(rect, startAngle, sweepAngle, false, paint);

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant EnergyDonutPainter oldDelegate) {
    return true;
  }
}
