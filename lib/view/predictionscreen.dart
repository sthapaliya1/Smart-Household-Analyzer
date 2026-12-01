import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../services/prediction_service.dart';
import '../services/historical_data_service.dart';
import 'app_theme.dart';

class PredictionScreen extends StatefulWidget {
  const PredictionScreen({super.key});

  @override
  State<PredictionScreen> createState() => _EnergyPredictionsScreenState();
}

class _EnergyPredictionsScreenState extends State<PredictionScreen> {
  static const Color ecoGreen = Color(0xFF09510A);

  // Backend URL for Flutter Web, desktop and Android emulator.
  static String get apiBaseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }

    return 'http://127.0.0.1:8000';
  }

  // Service for communicating with the trained LSTM.
  late final PredictionService predictionService = PredictionService(
    baseUrl: apiBaseUrl,
  );

  // Service for retrieving actual historical electricity readings.
  late final HistoricalDataService historicalService = HistoricalDataService(
    baseUrl: apiBaseUrl,
  );

  // Default date verified to contain 24 valid hourly readings.
  DateTime selectedDate = DateTime(2007, 1, 20);

  String selectedHorizon = '24 Hours';

  bool showPrediction = false;
  bool isLoading = false;

  String? errorMessage;

  List<double> predictionsKw = [];

  // ---------------------------------------------------------
  // 1. Historical reference date selection
  // ---------------------------------------------------------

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
        predictionsKw = [];
        errorMessage = null;
      });
    }
  }

  String formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }

  // Convert selected date to YYYY-MM-DD for FastAPI.
  String formatApiDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  // ---------------------------------------------------------
  // 2. Forecast horizon configuration
  // ---------------------------------------------------------

  int get expectedHorizon {
    switch (selectedHorizon) {
      case '1 Hour':
        return 1;

      case '24 Hours':
        return 24;

      case '7 Days':
        return 168;

      case '30 Days':
        return 720;

      default:
        return 24;
    }
  }

  // ---------------------------------------------------------
  // 3. Retrieve historical data and generate LSTM prediction
  // ---------------------------------------------------------

  Future<void> generatePrediction() async {
    if (isLoading) return;

    setState(() {
      isLoading = true;
      showPrediction = false;
      predictionsKw = [];
      errorMessage = null;
    });

    try {
      // Step 1:
      // Retrieve the 24 actual hourly electricity readings
      // for the selected historical reference date.

      final historicalResult = await historicalService.getPredictionHistory(
        formatApiDate(selectedDate),
      );

      final rawHistory = historicalResult['history'];

      final lastTimestamp = historicalResult['last_timestamp'];

      // Step 2:
      // Ensure the backend returned exactly 24 readings
      // and the timestamp of the last recorded hour.

      if (rawHistory is! List ||
          rawHistory.length != 24 ||
          lastTimestamp is! String) {
        throw Exception('Invalid historical input returned by the API.');
      }

      // Step 3:
      // Convert historical readings into List<double>.

      final List<double> history = rawHistory.map((value) {
        if (value is! num) {
          throw Exception('Historical readings must all be numbers.');
        }

        return value.toDouble();
      }).toList();

      if (history.any((value) => !value.isFinite)) {
        throw Exception('Historical readings contain invalid values.');
      }

      debugPrint('Selected historical date: ${formatApiDate(selectedDate)}');

      debugPrint('Historical readings retrieved: ${history.length}');

      debugPrint('Last historical timestamp: $lastTimestamp');

      // Step 4:
      // Send actual historical readings to the trained LSTM.

      final response = await predictionService.getPrediction(
        history: history,
        lastTimestamp: lastTimestamp,
        duration: selectedHorizon,
      );

      // Step 5:
      // Read the hourly prediction values returned by FastAPI.

      final dynamic responseValues = response['predictions_kw'];

      if (responseValues is! List) {
        throw Exception('Invalid response: predictions_kw is missing.');
      }

      final List<double> values = responseValues.map((value) {
        if (value is! num) {
          throw Exception('Prediction values must be numeric.');
        }

        return value.toDouble();
      }).toList();

      // Step 6:
      // Validate the number of predicted hours.

      if (values.length != expectedHorizon) {
        throw Exception(
          'Expected $expectedHorizon hourly predictions, '
          'but received ${values.length}.',
        );
      }

      if (values.any((value) => !value.isFinite)) {
        throw Exception('Prediction contains an invalid number.');
      }

      if (!mounted) return;

      // Step 7:
      // Update the UI with the generated predictions.

      setState(() {
        predictionsKw = values;
        showPrediction = true;
      });

      debugPrint('LSTM generated ${values.length} hourly predictions.');
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = error.toString();
        showPrediction = false;
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ---------------------------------------------------------
  // 4. Prepare electricity predictions for the chart
  // ---------------------------------------------------------

  // The LSTM predicts hourly power in kW.
  // Since each prediction represents one hour,
  // summing the hourly values produces energy in kWh.

  List<double> getChartValues() {
    if (predictionsKw.isEmpty) {
      return [];
    }

    int hoursPerInterval;

    if (selectedHorizon == '1 Hour') {
      hoursPerInterval = 1;
    } else if (selectedHorizon == '24 Hours') {
      hoursPerInterval = 3;
    } else {
      hoursPerInterval = 24;
    }

    final List<double> values = [];

    for (
      int index = 0;
      index < predictionsKw.length;
      index += hoursPerInterval
    ) {
      double total = 0;

      for (
        int hour = index;
        hour < index + hoursPerInterval && hour < predictionsKw.length;
        hour++
      ) {
        total += predictionsKw[hour];
      }

      values.add(total);
    }

    return values;
  }

  // Generate labels for the forecast chart.

  List<String> getChartLabels(int count) {
    if (selectedHorizon == '1 Hour') {
      return ['H1'];
    }

    if (selectedHorizon == '24 Hours') {
      return List.generate(count, (index) => '${index * 3 + 1}h');
    }

    return List.generate(count, (index) => 'D${index + 1}');
  }

  String get intervalDescription {
    if (selectedHorizon == '1 Hour') {
      return 'hourly';
    }

    if (selectedHorizon == '24 Hours') {
      return '3-hour';
    }

    return 'daily';
  }

  // ---------------------------------------------------------
  // 5. Reusable forecast summary card
  // ---------------------------------------------------------

  Widget buildMetricCard(String title, String value) {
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
            style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
          ),

          const SizedBox(height: 6),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // 6. Main screen
  // ---------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final List<double> values = getChartValues();

    final List<String> labels = getChartLabels(values.length);

    // Predicted total electricity consumption.

    final double totalEnergy = predictionsKw.fold(
      0.0,
      (sum, value) => sum + value,
    );

    // Average hourly predicted power.

    final double averagePower = predictionsKw.isEmpty
        ? 0
        : totalEnergy / predictionsKw.length;

    // Highest grouped prediction interval.

    final double highest = values.isEmpty
        ? 0
        : values.reduce((a, b) => a > b ? a : b);

    final int peakIndex = values.isEmpty ? 0 : values.indexOf(highest);

    final double maxY = highest > 0 ? highest * 1.25 : 1.0;

    return Scaffold(
      backgroundColor: context.backgroundColor,

      appBar: AppBar(
        backgroundColor: context.backgroundColor,
        title: Text(
          'Energy Predictions',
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
                'Explore future household energy usage '
                'with an LSTM forecast.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.blueGrey),
              ),
            ),

            const SizedBox(height: 20),

            // -------------------------------------------------
            // FORECAST SETTINGS SECTION
            // -------------------------------------------------
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: context.cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.borderColor),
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

                  // Historical date picker.
                  const Text(
                    'Historical Reference Date',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                  ),

                  const SizedBox(height: 10),

                  OutlinedButton.icon(
                    onPressed: isLoading ? null : chooseDate,

                    icon: Icon(
                      Icons.calendar_month,
                      color: context.ecoGreenColor,
                    ),

                    label: Text(
                      formatDate(selectedDate),
                      style: TextStyle(color: context.textColor),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Forecast horizon selection.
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

                          selectedColor: context.themed(
                            const Color(0xFFDCEEDC),
                            const Color(0xFF2E4A30),
                          ),

                          onSelected: isLoading
                              ? null
                              : (selected) {
                                  if (selected) {
                                    setState(() {
                                      selectedHorizon = option;
                                      showPrediction = false;
                                      predictionsKw = [];
                                      errorMessage = null;
                                    });
                                  }
                                },
                        ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Information about the selected forecast.
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),

                    decoration: BoxDecoration(
                      color: context.themed(
                        const Color(0xFFF2F8F2),
                        const Color(0xFF1F2A1F),
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),

                    child: Text(
                      'Selected horizon: Next $selectedHorizon. '
                      'The trained LSTM will generate predictions '
                      'using 24 actual hourly readings '
                      'from the selected historical date.',
                      style: TextStyle(
                        fontSize: 13,
                        color: context.softTextColor,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Generate prediction button.
                  SizedBox(
                    width: double.infinity,

                    child: ElevatedButton.icon(
                      onPressed: isLoading ? null : generatePrediction,

                      icon: isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.auto_awesome),

                      label: Text(
                        isLoading
                            ? 'Generating Prediction...'
                            : 'Generate LSTM Prediction',
                      ),

                      style: ElevatedButton.styleFrom(
                        backgroundColor: ecoGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Predictions use recorded hourly measurements '
                    'from the selected reference date. '
                    'Dates with missing readings cannot be '
                    'used as forecast inputs.',
                    style: TextStyle(fontSize: 12, color: Colors.blueGrey),
                  ),

                  // Display API or prediction errors.
                  if (errorMessage != null) ...[
                    const SizedBox(height: 12),

                    Text(
                      errorMessage!,
                      style: const TextStyle(fontSize: 13, color: Colors.red),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 20),

            // -------------------------------------------------
            // FORECAST RESULTS
            // -------------------------------------------------
            if (showPrediction && predictionsKw.isNotEmpty) ...[
              // -----------------------------------------------
              // FORECAST SUMMARY
              // -----------------------------------------------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: context.cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.borderColor),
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
                      'LSTM energy estimates for '
                      'the next $selectedHorizon.',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.blueGrey,
                      ),
                    ),

                    const SizedBox(height: 20),

                    LayoutBuilder(
                      builder: (context, constraints) => GridView(
                        shrinkWrap: true,

                        physics: const NeverScrollableScrollPhysics(),

                        // Phones: fixed tile height so the cards can't get too
                        // short for their text. Wider screens keep the
                        // original ratio.
                        gridDelegate: constraints.maxWidth < 500
                            ? const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                                mainAxisExtent: 96,
                              )
                            : const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 2.4,
                              ),

                        children: [
                          buildMetricCard(
                            'Estimated Total',
                            '${totalEnergy.toStringAsFixed(2)} kWh',
                          ),

                          buildMetricCard(
                            'Average Power',
                            '${averagePower.toStringAsFixed(2)} kW',
                          ),

                          buildMetricCard('Peak Interval', labels[peakIndex]),

                          buildMetricCard('Model Status', 'Connected'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // -----------------------------------------------
              // PREDICTION GRAPH
              // -----------------------------------------------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: context.cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.borderColor),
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
                      'Predicted $intervalDescription energy totals '
                      '(kWh) for the next $selectedHorizon.',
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
                        color: context.themed(
                          const Color(0xFFF7FAF7),
                          const Color(0xFF1A211A),
                        ),
                        borderRadius: BorderRadius.circular(10),

                        border: Border.all(
                          color: context.themed(
                            Colors.grey.shade300,
                            Colors.white24,
                          ),
                        ),
                      ),

                      child: LineChart(
                        LineChartData(
                          minX: 0,

                          maxX: values.length == 1
                              ? 1
                              : (values.length - 1).toDouble(),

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
                                for (
                                  int index = 0;
                                  index < values.length;
                                  index++
                                )
                                  FlSpot(index.toDouble(), values[index]),
                              ],

                              isCurved: values.length > 2,

                              color: context.ecoGreenColor,
                              barWidth: 3,

                              dotData: FlDotData(show: values.length <= 8),

                              belowBarData: BarAreaData(
                                show: true,
                                color: context.ecoGreenColor.withValues(
                                  alpha: 0.10,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Forecasts are generated from 24 actual '
                      'hourly readings for the selected date. '
                      'Forecasts are estimates, not recorded '
                      'future measurements.',
                      style: TextStyle(fontSize: 12, color: Colors.blueGrey),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],

            // -------------------------------------------------
            // ABOUT THE PREDICTION MODEL
            // -------------------------------------------------
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: context.cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.borderColor),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'About the Prediction Model',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Icon(
                        Icons.psychology,
                        color: context.ecoGreenColor,
                        size: 28,
                      ),

                      const SizedBox(width: 10),

                      const Expanded(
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
                    'Model status: Connected to FastAPI '
                    'using historical dataset input.',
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
