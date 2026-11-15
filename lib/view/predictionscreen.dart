import 'package:flutter/material.dart';

import '../controller/prediction_api.dart';
import '../model/forecast_model.dart';
import 'forecast_chart.dart';

class PredictionScreen extends StatefulWidget {
  /// Backend client. Defaults to [HttpPredictionApi]; tests pass a fake.
  final PredictionApi? api;

  const PredictionScreen({super.key, this.api});

  /// Dates the backend can forecast: it needs the 24 dataset hours before
  /// midnight of the chosen date.
  static final DateTime firstDate = DateTime(2006, 12, 18);
  static final DateTime lastDate = DateTime(2010, 11, 26);

  /// Default date, in the unseen test period (from 2010-04-24 17:00).
  static final DateTime defaultDate = DateTime(2010, 10, 1);

  static const Map<String, int> horizons = {
    '1 Hour': 1,
    '24 Hours': 24,
    '7 Days': 168,
    '30 Days': 720,
  };

  @override
  State<PredictionScreen> createState() => _EnergyPredictionsScreenState();
}

class _EnergyPredictionsScreenState extends State<PredictionScreen> {
  static const Color ecoGreen = Color(0xFF09510A);

  late final PredictionApi _api;
  late final bool _ownsApi;

  DateTime selectedDate = PredictionScreen.defaultDate;

  String selectedHorizon = '24 Hours';

  ForecastResult? _result;
  String? _error;
  bool _unreachable = false;
  bool _loading = false;

  /// Ignores responses that arrive after a newer request was started.
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _ownsApi = widget.api == null;
    _api = widget.api ?? HttpPredictionApi();
  }

  @override
  void dispose() {
    if (_ownsApi) _api.close();
    super.dispose();
  }

  int get _horizonHours => PredictionScreen.horizons[selectedHorizon]!;

  Future<void> _runForecast() async {
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await _api.fetchForecast(
        date: selectedDate,
        horizonHours: _horizonHours,
      );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _result = result;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _result = null;
        _loading = false;
        _error = e is PredictionApiException
            ? e.message
            : 'Something went wrong: $e';
        _unreachable = e is PredictionApiException && e.unreachable;
      });
    }
  }

  /// After the first forecast, changing a setting refreshes it.
  void _settingsChanged() {
    if (_result != null || _error != null || _loading) {
      _runForecast();
    }
  }

  Future<void> chooseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: PredictionScreen.firstDate,
      lastDate: PredictionScreen.lastDate,
    );

    if (picked != null && mounted) {
      setState(() => selectedDate = picked);
      _settingsChanged();
    }
  }

  String formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  String _formatPeak(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    return '${_weekdays[time.weekday - 1]} '
        '${time.month}/${time.day} $hour:00';
  }

  BoxDecoration get _cardDecoration => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: Colors.black),
  );

  @override
  Widget build(BuildContext context) {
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
                'Forecast household energy usage with the '
                'trained LSTM model and compare it with '
                'what was actually measured.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.blueGrey),
              ),
            ),

            const SizedBox(height: 20),

            _buildSettingsCard(),

            const SizedBox(height: 20),

            if (_loading) ...[
              _buildLoadingCard(),
              const SizedBox(height: 20),
            ] else if (_error != null) ...[
              _buildErrorCard(),
              const SizedBox(height: 20),
            ] else if (_result != null) ...[
              _buildSummaryCard(_result!),
              const SizedBox(height: 20),
              _buildChartCard(_result!),
              const SizedBox(height: 20),
            ],

            _buildAboutCard(),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Forecast Settings',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          const Text(
            'Select a historical start date '
            'and forecast period.',
            style: TextStyle(fontSize: 14, color: Colors.blueGrey),
          ),

          const SizedBox(height: 20),

          const Text(
            'Forecast Start Date',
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
              for (final option in PredictionScreen.horizons.keys)
                ChoiceChip(
                  label: Text(option),
                  selected: selectedHorizon == option,
                  selectedColor: const Color(0xFFDCEEDC),

                  onSelected: (selected) {
                    if (selected && selectedHorizon != option) {
                      setState(() => selectedHorizon = option);
                      _settingsChanged();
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
              'Starts at midnight on ${formatDate(selectedDate)} and uses '
              'the 24 measured hours before it. The LSTM predicts one '
              'hour at a time, feeding each prediction back in, for the '
              'next $selectedHorizon ($_horizonHours h).',
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _loading ? null : _runForecast,
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Run Forecast'),
              style: ElevatedButton.styleFrom(
                backgroundColor: ecoGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'Forecasts come from the trained LSTM served by '
            'the EcoPulse backend.',
            style: TextStyle(fontSize: 12, color: Colors.blueGrey),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration,
      child: const Row(
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 3, color: ecoGreen),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              'Running the LSTM forecast…',
              style: TextStyle(fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4F4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _unreachable ? Icons.cloud_off : Icons.error_outline,
                color: Colors.red.shade700,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Forecast unavailable',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(_error!, style: const TextStyle(fontSize: 14)),

          if (_unreachable) ...[
            const SizedBox(height: 12),
            const Text(
              'Make sure the backend is running. From the backend '
              'folder:',
              style: TextStyle(fontSize: 13, color: Colors.black87),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: const SelectableText(
                '.venv/Scripts/python.exe -m uvicorn main:app --port 8000',
                style: TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
          ],

          const SizedBox(height: 14),

          OutlinedButton.icon(
            onPressed: _runForecast,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildSplitBanner(DataSplit split) {
    final (
      IconData icon,
      Color color,
      String title,
      String body,
    ) = switch (split) {
      DataSplit.test => (
        Icons.verified,
        ecoGreen,
        'Unseen test period',
        'The model never saw this data during training, so this is a '
            'fair accuracy check.',
      ),
      DataSplit.validation => (
        Icons.tune,
        const Color(0xFF1565C0),
        'Validation period',
        'Used to pick the best training epoch, not to fit the model, '
            'so accuracy here is close to unseen data.',
      ),
      DataSplit.train => (
        Icons.school,
        const Color(0xFFB26A00),
        'Training period',
        'The model learned from this data, so accuracy here looks '
            'better than it would on new data.',
      ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(body, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(ForecastResult result) {
    final summary = result.summary;
    final accuracy = result.accuracy;
    final fullyCompared =
        accuracy != null && accuracy.hoursCompared == result.horizonHours;

    final tiles = <_StatTileData>[
      _StatTileData(
        'Predicted Total',
        '${summary.totalKwh.toStringAsFixed(2)} kWh',
        fullyCompared
            ? 'Actual: ${accuracy.actualKwh.toStringAsFixed(2)} kWh'
            : null,
      ),
      _StatTileData(
        'Average Power',
        '${summary.averageKw.toStringAsFixed(2)} kW',
        'over ${summary.hours} h',
      ),
      _StatTileData(
        'Peak Hour',
        '${summary.peakKw.toStringAsFixed(2)} kW',
        _formatPeak(summary.peakTime),
      ),
      accuracy == null
          ? const _StatTileData('Accuracy vs Actual', 'No actuals', null)
          : _StatTileData(
              'Accuracy vs Actual',
              'MAE ${accuracy.maeKw.toStringAsFixed(2)} kW',
              '${accuracy.withinHalfKwPct.toStringAsFixed(0)}% within '
                  '±0.5 kW',
            ),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Forecast Summary',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Text(
            'LSTM forecast for the next $selectedHorizon from '
            '${formatDate(result.date)}.',
            style: const TextStyle(fontSize: 14, color: Colors.blueGrey),
          ),

          const SizedBox(height: 14),

          _buildSplitBanner(result.dataSplit),

          const SizedBox(height: 14),

          // Fixed tile height instead of an aspect ratio, so tiles
          // don't get too short to hold their text on narrow phones.
          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 96,
            ),
            children: [for (final tile in tiles) _StatTile(tile)],
          ),

          if (accuracy != null && !fullyCompared) ...[
            const SizedBox(height: 10),
            Text(
              'Only ${accuracy.hoursCompared} of ${result.horizonHours} '
              'hours have measured values to compare with.',
              style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildChartCard(ForecastResult result) {
    final String description;
    if (result.horizonHours == 1) {
      description =
          'The 24 measured hours the model used (kW) and its '
          'prediction for the next hour.';
    } else if (result.horizonHours <= 24) {
      description =
          'Hourly average power (kW) for the next '
          '${result.horizonHours} hours.';
    } else {
      description = 'Daily energy (kWh) for the next $selectedHorizon.';
    }

    final interpolated = result.history.where((h) => h.interpolated).length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Predicted vs Actual',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Text(
            description,
            style: const TextStyle(fontSize: 14, color: Colors.blueGrey),
          ),

          const SizedBox(height: 16),

          ForecastChart(result: result),

          const SizedBox(height: 12),

          Text(
            'Actual values are the measured readings from the UCI '
            'dataset; gaps mean no reading was recorded.'
            '${interpolated > 0 ? ' $interpolated missing input '
                      'hour${interpolated == 1 ? ' was' : 's were'} '
                      'interpolated.' : ''}',
            style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration,

      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About the Prediction Model',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),

          SizedBox(height: 16),

          Row(
            children: [
              Icon(Icons.psychology, color: ecoGreen, size: 28),

              SizedBox(width: 10),

              Expanded(
                child: Text(
                  'Long Short-Term Memory (LSTM)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),

          SizedBox(height: 12),

          Text(
            'The LSTM looks at the last 24 hours of household power '
            'together with the hour of day and day of week, and '
            'predicts the next hour.',
            style: TextStyle(fontSize: 14, height: 1.5),
          ),

          SizedBox(height: 15),

          Divider(),

          Text(
            'Dataset: UCI Individual Household '
            'Electric Power Consumption (2006-2010)',
          ),

          SizedBox(height: 10),

          Text(
            'Forecast options: 1 hour, 24 hours, '
            '7 days, 30 days',
          ),

          SizedBox(height: 10),

          Text(
            'Next-hour accuracy on unseen test data: MAE 0.35 kW '
            '(previous-hour baseline: 0.39 kW)',
          ),

          SizedBox(height: 10),

          Text(
            'Model status: Trained and served by the EcoPulse backend',
            style: TextStyle(color: Colors.blueGrey),
          ),
        ],
      ),
    );
  }
}

class _StatTileData {
  final String label;
  final String value;
  final String? caption;

  const _StatTileData(this.label, this.value, this.caption);
}

class _StatTile extends StatelessWidget {
  final _StatTileData data;

  const _StatTile(this.data);

  @override
  Widget build(BuildContext context) {
    return Container(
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
              data.label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
            ),

            const SizedBox(height: 6),

            Text(
              data.value,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),

            if (data.caption != null) ...[
              const SizedBox(height: 4),
              Text(
                data.caption!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
