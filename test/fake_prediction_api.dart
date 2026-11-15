import 'dart:math' as math;

import 'package:smart_household_analyzer/controller/prediction_api.dart';
import 'package:smart_household_analyzer/model/forecast_model.dart';

/// In-memory stand-in for the backend: a daily-shaped curve for the
/// prediction and a slightly different one for the "actual" readings.
class FakePredictionApi implements PredictionApi {
  /// When set, every request fails with this error.
  PredictionApiException? error;

  /// Requests received, as (date, horizonHours).
  final List<(DateTime, int)> requests = [];

  DataSplit split;

  FakePredictionApi({this.error, this.split = DataSplit.test});

  @override
  String get baseUrl => 'http://fake-backend:8000';

  @override
  Future<ForecastResult> fetchForecast({
    required DateTime date,
    required int horizonHours,
  }) async {
    requests.add((date, horizonHours));
    final failure = error;
    if (failure != null) throw failure;
    return buildFakeForecast(date, horizonHours, split: split);
  }

  @override
  void close() {}
}

double _profile(int hour, double offset) =>
    1.0 + 0.8 * math.sin((hour - 6 + offset) / 24 * 2 * math.pi).abs();

ForecastResult buildFakeForecast(
  DateTime date,
  int horizonHours, {
  DataSplit split = DataSplit.test,
}) {
  final start = DateTime(date.year, date.month, date.day);
  final history = [
    for (var i = 24; i >= 1; i--)
      HistoryPoint(
        time: start.subtract(Duration(hours: i)),
        kw: _profile(24 - i, 0.5),
        interpolated: i == 5,
      ),
  ];
  final forecast = [
    for (var i = 0; i < horizonHours; i++)
      ForecastPoint(
        time: start.add(Duration(hours: i)),
        predictedKw: _profile(i % 24, 0),
        actualKw: _profile(i % 24, 1.5),
      ),
  ];

  final predicted = [for (final p in forecast) p.predictedKw];
  final actual = [for (final p in forecast) p.actualKw!];
  final total = predicted.reduce((a, b) => a + b);
  final peak = predicted.indexOf(predicted.reduce(math.max));
  final errors = [
    for (var i = 0; i < predicted.length; i++) (predicted[i] - actual[i]).abs(),
  ];
  final mae = errors.reduce((a, b) => a + b) / errors.length;

  return ForecastResult(
    date: start,
    horizonHours: horizonHours,
    dataSplit: split,
    history: history,
    forecast: forecast,
    summary: ForecastSummary(
      hours: horizonHours,
      totalKwh: total,
      averageKw: total / horizonHours,
      peakTime: forecast[peak].time,
      peakKw: predicted[peak],
    ),
    accuracy: ForecastAccuracy(
      maeKw: mae,
      rmseKw: mae * 1.2,
      withinHalfKwPct:
          errors.where((e) => e <= 0.5).length / errors.length * 100,
      hoursCompared: horizonHours,
      predictedKwh: total,
      actualKwh: actual.reduce((a, b) => a + b),
    ),
  );
}
