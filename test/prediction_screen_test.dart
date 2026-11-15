// Behaviour tests for the Predictions screen and its backend client.

import 'dart:convert';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:smart_household_analyzer/controller/prediction_api.dart';
import 'package:smart_household_analyzer/model/forecast_model.dart';
import 'package:smart_household_analyzer/view/predictionscreen.dart';

import 'fake_prediction_api.dart';

Future<void> _pump(WidgetTester tester, PredictionApi api) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: PredictionScreen(api: api)));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String text) async {
  final finder = find.text(text).first;
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

const _sampleJson = {
  'date': '2010-10-01',
  'horizon_hours': 2,
  'data_split': 'test',
  'history': [
    {'time': '2010-09-30T22:00:00', 'kw': 1.2, 'interpolated': false},
    {'time': '2010-09-30T23:00:00', 'kw': 0.9, 'interpolated': true},
  ],
  'forecast': [
    {'time': '2010-10-01T00:00:00', 'predicted_kw': 0.8, 'actual_kw': 0.7},
    {'time': '2010-10-01T01:00:00', 'predicted_kw': 0.6, 'actual_kw': null},
  ],
  'summary': {
    'hours': 2,
    'total_kwh': 1.4,
    'average_kw': 0.7,
    'peak_time': '2010-10-01T00:00:00',
    'peak_kw': 0.8,
  },
  'accuracy': {
    'mae_kw': 0.1,
    'rmse_kw': 0.1,
    'within_0_5_kw_pct': 100.0,
    'hours_compared': 1,
    'predicted_kwh': 0.8,
    'actual_kwh': 0.7,
  },
};

void main() {
  group('PredictionScreen', () {
    testWidgets('shows a test-period forecast after Run Forecast', (
      tester,
    ) async {
      final api = FakePredictionApi();
      await _pump(tester, api);

      // Nothing is requested until the user asks.
      expect(api.requests, isEmpty);
      expect(find.text('Forecast Summary'), findsNothing);

      await _tap(tester, 'Run Forecast');

      expect(api.requests, [(DateTime(2010, 10, 1), 24)]);
      final expected = buildFakeForecast(DateTime(2010, 10, 1), 24);

      expect(find.text('Forecast Summary'), findsOneWidget);
      expect(find.text('Unseen test period'), findsOneWidget);
      expect(
        find.text('${expected.summary.totalKwh.toStringAsFixed(2)} kWh'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Actual: ${expected.accuracy!.actualKwh.toStringAsFixed(2)} kWh',
        ),
        findsOneWidget,
      );
      expect(
        find.text('MAE ${expected.accuracy!.maeKw.toStringAsFixed(2)} kW'),
        findsOneWidget,
      );

      await _scrollTo(tester, find.byType(LineChart));
      expect(find.text('Predicted vs Actual'), findsOneWidget);
      expect(find.text('LSTM predicted'), findsOneWidget);
      expect(find.text('Actual'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('1-hour forecast also charts the 24 input hours', (
      tester,
    ) async {
      final api = FakePredictionApi();
      await _pump(tester, api);
      await _tap(tester, '1 Hour');
      await _tap(tester, 'Run Forecast');

      await _scrollTo(tester, find.byType(LineChart));
      expect(find.text('Past 24 h (model input)'), findsOneWidget);
      final chart = tester.widget<LineChart>(find.byType(LineChart));
      // history (24) + predicted line from the last input hour to the forecast.
      expect(chart.data.lineBarsData.first.spots, hasLength(24));
      expect(chart.data.maxX, 24);
    });

    testWidgets('changing the horizon refreshes a shown forecast', (
      tester,
    ) async {
      final api = FakePredictionApi();
      await _pump(tester, api);
      await _tap(tester, 'Run Forecast');
      await _tap(tester, '30 Days');

      expect(api.requests.map((r) => r.$2), [24, 720]);
      await _scrollTo(tester, find.byType(LineChart));
      expect(find.text('Daily energy (kWh) for the next 30 Days.'), findsOne);
      final chart = tester.widget<LineChart>(find.byType(LineChart));
      expect(chart.data.lineBarsData.last.spots, hasLength(30));
    });

    testWidgets('labels training-period dates', (tester) async {
      await _pump(tester, FakePredictionApi(split: DataSplit.train));
      await _tap(tester, 'Run Forecast');
      expect(find.text('Training period'), findsOneWidget);
    });

    testWidgets('shows an error card with Retry when the backend is down', (
      tester,
    ) async {
      final api = FakePredictionApi(
        error: const PredictionApiException(
          'Could not reach the forecast server at http://localhost:8000.',
          unreachable: true,
        ),
      );
      await _pump(tester, api);
      await _tap(tester, 'Run Forecast');

      expect(find.text('Forecast unavailable'), findsOneWidget);
      expect(
        find.text(
          'Could not reach the forecast server at http://localhost:8000.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('.venv/Scripts/python.exe -m uvicorn main:app --port 8000'),
        findsOneWidget,
      );
      expect(find.text('Forecast Summary'), findsNothing);

      // Backend comes back: Retry loads the forecast.
      api.error = null;
      await _tap(tester, 'Retry');
      expect(find.text('Forecast unavailable'), findsNothing);
      expect(find.text('Forecast Summary'), findsOneWidget);
      expect(api.requests, hasLength(2));
    });

    testWidgets('server-side errors show the message without the start hint', (
      tester,
    ) async {
      await _pump(
        tester,
        FakePredictionApi(
          error: const PredictionApiException('The 24 hours have a gap.'),
        ),
      );
      await _tap(tester, 'Run Forecast');
      expect(find.text('The 24 hours have a gap.'), findsOneWidget);
      expect(find.textContaining('uvicorn'), findsNothing);
      expect(find.text('Retry'), findsOneWidget);
    });
  });

  group('HttpPredictionApi', () {
    test('requests /forecast and parses the response', () async {
      late Uri requested;
      final api = HttpPredictionApi(
        baseUrl: 'http://backend:8000',
        client: MockClient((request) async {
          requested = request.url;
          return http.Response(jsonEncode(_sampleJson), 200);
        }),
      );

      final result = await api.fetchForecast(
        date: DateTime(2010, 10, 1),
        horizonHours: 2,
      );

      expect(requested.path, '/forecast');
      expect(requested.queryParameters, {
        'date': '2010-10-01',
        'horizon_hours': '2',
      });
      expect(result.dataSplit, DataSplit.test);
      expect(result.history.last.interpolated, isTrue);
      expect(result.forecast.first.actualKw, 0.7);
      expect(result.forecast.last.actualKw, isNull);
      expect(result.summary.totalKwh, 1.4);
      expect(result.accuracy!.hoursCompared, 1);
      // Only one hour has an actual, so the day has no actual total.
      expect(result.dailyEnergy.single.actualKwh, isNull);
      expect(result.dailyEnergy.single.predictedKwh, closeTo(1.4, 1e-9));
    });

    test('surfaces FastAPI error details', () async {
      final api = HttpPredictionApi(
        baseUrl: 'http://backend:8000',
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({'detail': 'date must be between A and B'}),
            422,
          ),
        ),
      );
      await expectLater(
        api.fetchForecast(date: DateTime(2006, 1, 1), horizonHours: 24),
        throwsA(
          isA<PredictionApiException>()
              .having(
                (e) => e.message,
                'message',
                'date must be between A and B',
              )
              .having((e) => e.unreachable, 'unreachable', isFalse),
        ),
      );
    });

    test('reports an unreachable server', () async {
      final api = HttpPredictionApi(
        baseUrl: 'http://backend:8000',
        client: MockClient((_) async => throw http.ClientException('refused')),
      );
      await expectLater(
        api.fetchForecast(date: DateTime(2010, 10, 1), horizonHours: 24),
        throwsA(
          isA<PredictionApiException>().having(
            (e) => e.unreachable,
            'unreachable',
            isTrue,
          ),
        ),
      );
    });

    test('defaults to 10.0.2.2 on Android and localhost elsewhere', () {
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(defaultApiBaseUrl(), 'http://10.0.2.2:8000');
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      expect(defaultApiBaseUrl(), 'http://localhost:8000');
    });
  });
}
