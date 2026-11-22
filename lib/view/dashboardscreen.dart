import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../services/historical_data_service.dart';
import 'app_theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DateTime selectedDate = DateTime(2006, 12, 17);

  bool isLoading = false;
  String? errorMessage;

  Map<String, dynamic>? dashboardData;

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
  void initState() {
    super.initState();
    loadDashboardData();
  }

  String formatApiDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  String formatDisplayDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }

  double numberValue(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return 0.0;
  }

  Future<void> loadDashboardData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
      dashboardData = null;
    });

    try {
      final result = await historicalService.getDailySummary(
        formatApiDate(selectedDate),
      );

      if (!mounted) return;

      setState(() {
        dashboardData = result;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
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
      });

      await loadDashboardData();
    }
  }

  Widget buildSummaryCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: iconColor, size: 30),

          const SizedBox(height: 10),

          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14),
          ),

          const SizedBox(height: 8),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildEnergyCategory(
    String categoryName,
    double energyUsage,
    double totalUsage,
    Color barColor,
  ) {
    final progress = totalUsage > 0
        ? (energyUsage / totalUsage).clamp(0.0, 1.0)
        : 0.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  categoryName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              Text(
                '${energyUsage.toStringAsFixed(2)} kWh',
                style: const TextStyle(fontSize: 14, color: Colors.blueGrey),
              ),
            ],
          ),

          const SizedBox(height: 8),

          LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            backgroundColor: context.themed(
              Colors.grey.shade200,
              Colors.white12,
            ),
            color: barColor,
            borderRadius: BorderRadius.circular(8),
          ),
        ],
      ),
    );
  }

  Widget buildNavigationCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String description,
    required String actionText,
    required String route,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.cardColor,
        border: Border.all(color: context.borderColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            description,
            style: const TextStyle(fontSize: 14, color: Colors.blueGrey),
          ),

          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),

          InkWell(
            onTap: () {
              Navigator.pushNamed(context, route);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    actionText,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.blueGrey,
                    ),
                  ),

                  const SizedBox(width: 8),

                  const Icon(
                    Icons.arrow_forward,
                    color: Colors.blueGrey,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = dashboardData;

    final totalUsage = numberValue(data?['total_energy_kwh']);

    final averagePower = numberValue(data?['average_power_kw']);

    final peakPower = numberValue(data?['peak_power_kw']);

    final validHours = (data?['valid_hours'] as num?)?.toInt() ?? 0;

    final isComplete = data?['is_complete'] == true;

    final breakdownComplete = data?['breakdown_complete'] == true;

    final highestCategory =
        data?['highest_category'] as String? ?? 'Unavailable';

    final categories =
        (data?['categories_kwh'] as Map?)?.cast<String, dynamic>() ??
        <String, dynamic>{};

    return Scaffold(
      backgroundColor: context.backgroundColor,

      appBar: AppBar(
        backgroundColor: context.backgroundColor,
        title: Text(
          'Dashboard',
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
                'Your household energy at a glance.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.blueGrey),
              ),
            ),

            const SizedBox(height: 20),

            // Historical date selection
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.borderColor),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Selected Period',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  InkWell(
                    onTap: isLoading ? null : chooseDate,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_month,
                            color: context.ecoGreenColor,
                          ),

                          const SizedBox(width: 6),

                          Text(
                            formatDisplayDate(selectedDate),
                            style: TextStyle(color: context.ecoGreenColor),
                          ),

                          Icon(
                            Icons.arrow_drop_down,
                            color: context.ecoGreenColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Loading indicator
            if (isLoading) ...[
              Center(
                child: CircularProgressIndicator(color: context.ecoGreenColor),
              ),
              const SizedBox(height: 20),
            ],

            // Error message with retry action
            if (errorMessage != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.themed(
                    const Color(0xFFFFF3F3),
                    const Color(0xFF3B1F1F),
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red),

                    const SizedBox(height: 8),

                    Text(
                      errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),

                    const SizedBox(height: 12),

                    OutlinedButton(
                      onPressed: loadDashboardData,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Display real measurements
            if (data != null) ...[
              if (!isComplete) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.themed(
                      const Color(0xFFFFF7E8),
                      const Color(0xFF3A2F1A),
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Partial data: $validHours of 24 '
                    'hours have valid readings. '
                    'Totals exclude missing hours.',
                    style: TextStyle(
                      fontSize: 13,
                      color: context.softTextColor,
                    ),
                  ),
                ),

                const SizedBox(height: 16),
              ],

              // Summary metrics
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: buildSummaryCard(
                        icon: Icons.bolt,
                        iconColor: Colors.blue,
                        title: 'Total Usage',
                        value: '${totalUsage.toStringAsFixed(2)} kWh',
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: buildSummaryCard(
                        icon: Icons.category_outlined,
                        iconColor: Colors.green,
                        title: 'Highest Category',
                        value: highestCategory,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Additional measured metrics
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: buildSummaryCard(
                        icon: Icons.speed,
                        iconColor: context.ecoGreenColor,
                        title: 'Average Power',
                        value: '${averagePower.toStringAsFixed(2)} kW',
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: buildSummaryCard(
                        icon: Icons.trending_up,
                        iconColor: Colors.orange,
                        title: 'Peak Hour',
                        value: '${peakPower.toStringAsFixed(2)} kW',
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Energy overview
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: context.cardColor,
                  border: Border.all(color: context.borderColor),
                  borderRadius: BorderRadius.circular(12),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Energy Overview',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Electricity consumption by category',
                      style: TextStyle(fontSize: 14, color: Colors.blueGrey),
                    ),

                    const SizedBox(height: 20),

                    buildEnergyCategory(
                      'Kitchen',
                      numberValue(categories['Kitchen']),
                      totalUsage,
                      Colors.orange,
                    ),

                    buildEnergyCategory(
                      'Laundry & Utility',
                      numberValue(categories['Laundry & Utility']),
                      totalUsage,
                      Colors.green,
                    ),

                    buildEnergyCategory(
                      'Water Heating & AC',
                      numberValue(categories['Water Heating & AC']),
                      totalUsage,
                      Colors.blue,
                    ),

                    if (breakdownComplete)
                      buildEnergyCategory(
                        'Other / Unmetered',
                        numberValue(categories['Other / Unmetered']),
                        totalUsage,
                        Colors.purple,
                      )
                    else
                      const Padding(
                        padding: EdgeInsets.only(bottom: 16),
                        child: Text(
                          'Full category breakdown unavailable '
                          'because some sub-meter readings '
                          'are missing.',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ),

                    const SizedBox(height: 12),

                    InkWell(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/energy-breakdown',
                          arguments: selectedDate,
                        );
                      },

                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),

                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'View Energy Breakdown',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: context.linkBlueColor,
                              ),
                            ),

                            const SizedBox(width: 8),

                            Icon(
                              Icons.arrow_forward,
                              color: context.linkBlueColor,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],

            // Usage History navigation
            buildNavigationCard(
              icon: Icons.bar_chart,
              iconColor: Colors.blueGrey,
              title: 'Usage History',
              description:
                  'Explore how household electricity '
                  'consumption changes over time.',
              actionText: 'View Usage History',
              route: '/usage-history',
            ),

            const SizedBox(height: 20),

            // Energy Prediction navigation
            buildNavigationCard(
              icon: Icons.trending_up,
              iconColor: Colors.green,
              title: 'Energy Prediction',
              description:
                  'Explore estimated future electricity '
                  'consumption using an LSTM model.',
              actionText: 'View Predictions',
              route: '/predictions',
            ),
          ],
        ),
      ),
    );
  }
}
