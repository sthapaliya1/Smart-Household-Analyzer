// Response models for the backend's GET /forecast endpoint.

class HistoryPoint {
  final DateTime time;
  final double kw;
  final bool interpolated;

  const HistoryPoint({
    required this.time,
    required this.kw,
    this.interpolated = false,
  });

  factory HistoryPoint.fromJson(Map<String, dynamic> json) => HistoryPoint(
    time: DateTime.parse(json['time'] as String),
    kw: (json['kw'] as num).toDouble(),
    interpolated: json['interpolated'] as bool? ?? false,
  );
}

class ForecastPoint {
  final DateTime time;
  final double predictedKw;

  /// The measured value for this hour, or null when the dataset has none.
  final double? actualKw;

  const ForecastPoint({
    required this.time,
    required this.predictedKw,
    this.actualKw,
  });

  factory ForecastPoint.fromJson(Map<String, dynamic> json) => ForecastPoint(
    time: DateTime.parse(json['time'] as String),
    predictedKw: (json['predicted_kw'] as num).toDouble(),
    actualKw: (json['actual_kw'] as num?)?.toDouble(),
  );
}

class ForecastSummary {
  final int hours;
  final double totalKwh;
  final double averageKw;
  final DateTime peakTime;
  final double peakKw;

  const ForecastSummary({
    required this.hours,
    required this.totalKwh,
    required this.averageKw,
    required this.peakTime,
    required this.peakKw,
  });

  factory ForecastSummary.fromJson(Map<String, dynamic> json) =>
      ForecastSummary(
        hours: json['hours'] as int,
        totalKwh: (json['total_kwh'] as num).toDouble(),
        averageKw: (json['average_kw'] as num).toDouble(),
        peakTime: DateTime.parse(json['peak_time'] as String),
        peakKw: (json['peak_kw'] as num).toDouble(),
      );
}

class ForecastAccuracy {
  final double maeKw;
  final double rmseKw;
  final double withinHalfKwPct;
  final int hoursCompared;
  final double predictedKwh;
  final double actualKwh;

  const ForecastAccuracy({
    required this.maeKw,
    required this.rmseKw,
    required this.withinHalfKwPct,
    required this.hoursCompared,
    required this.predictedKwh,
    required this.actualKwh,
  });

  factory ForecastAccuracy.fromJson(Map<String, dynamic> json) =>
      ForecastAccuracy(
        maeKw: (json['mae_kw'] as num).toDouble(),
        rmseKw: (json['rmse_kw'] as num).toDouble(),
        withinHalfKwPct: (json['within_0_5_kw_pct'] as num).toDouble(),
        hoursCompared: json['hours_compared'] as int,
        predictedKwh: (json['predicted_kwh'] as num).toDouble(),
        actualKwh: (json['actual_kwh'] as num).toDouble(),
      );
}

/// Which part of the dataset a forecast date falls in.
enum DataSplit {
  train,
  validation,
  test;

  static DataSplit parse(String value) => switch (value) {
    'train' => DataSplit.train,
    'validation' => DataSplit.validation,
    _ => DataSplit.test,
  };
}

/// One day of a multi-day forecast, in kWh.
class DailyEnergy {
  final DateTime day;
  final double predictedKwh;

  /// Null unless every hour of the day has a measured value.
  final double? actualKwh;

  const DailyEnergy({
    required this.day,
    required this.predictedKwh,
    this.actualKwh,
  });
}

class ForecastResult {
  final DateTime date;
  final int horizonHours;
  final DataSplit dataSplit;
  final List<HistoryPoint> history;
  final List<ForecastPoint> forecast;
  final ForecastSummary summary;

  /// Comparison with the measured values, or null when there are none.
  final ForecastAccuracy? accuracy;

  const ForecastResult({
    required this.date,
    required this.horizonHours,
    required this.dataSplit,
    required this.history,
    required this.forecast,
    required this.summary,
    this.accuracy,
  });

  factory ForecastResult.fromJson(Map<String, dynamic> json) => ForecastResult(
    date: DateTime.parse(json['date'] as String),
    horizonHours: json['horizon_hours'] as int,
    dataSplit: DataSplit.parse(json['data_split'] as String),
    history: [
      for (final item in json['history'] as List)
        HistoryPoint.fromJson(item as Map<String, dynamic>),
    ],
    forecast: [
      for (final item in json['forecast'] as List)
        ForecastPoint.fromJson(item as Map<String, dynamic>),
    ],
    summary: ForecastSummary.fromJson(json['summary'] as Map<String, dynamic>),
    accuracy: json['accuracy'] == null
        ? null
        : ForecastAccuracy.fromJson(json['accuracy'] as Map<String, dynamic>),
  );

  /// Hourly predictions grouped into calendar days (hourly kW sums to kWh).
  List<DailyEnergy> get dailyEnergy {
    final days = <DailyEnergy>[];
    for (var start = 0; start < forecast.length; start += 24) {
      final hours = forecast.sublist(
        start,
        start + 24 > forecast.length ? forecast.length : start + 24,
      );
      final predicted = hours.fold<double>(0, (sum, p) => sum + p.predictedKw);
      final complete =
          hours.length == 24 && hours.every((p) => p.actualKw != null);
      days.add(
        DailyEnergy(
          day: hours.first.time,
          predictedKwh: predicted,
          actualKwh: complete
              ? hours.fold<double>(0, (sum, p) => sum + p.actualKw!)
              : null,
        ),
      );
    }
    return days;
  }
}
