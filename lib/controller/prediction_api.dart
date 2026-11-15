// Client for the EcoPulse forecast backend (backend/main.py).

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../model/forecast_model.dart';

/// Base URL from `--dart-define=API_BASE_URL=...`, if given.
const String _apiBaseUrlOverride = String.fromEnvironment('API_BASE_URL');

/// Where the backend runs during development.
///
/// The Android emulator reaches the host computer at 10.0.2.2; everything
/// else (web, desktop, iOS simulator) uses localhost. Uses
/// [defaultTargetPlatform] instead of dart:io so it also works on web.
String defaultApiBaseUrl() {
  if (_apiBaseUrlOverride.isNotEmpty) return _apiBaseUrlOverride;
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8000';
  }
  return 'http://localhost:8000';
}

class PredictionApiException implements Exception {
  final String message;

  /// True when the backend could not be reached at all.
  final bool unreachable;

  const PredictionApiException(this.message, {this.unreachable = false});

  @override
  String toString() => message;
}

/// What the Predictions screen needs from the backend. Tests pass a fake.
abstract class PredictionApi {
  String get baseUrl;

  Future<ForecastResult> fetchForecast({
    required DateTime date,
    required int horizonHours,
  });

  void close() {}
}

class HttpPredictionApi implements PredictionApi {
  @override
  final String baseUrl;
  final http.Client _client;
  final Duration timeout;

  HttpPredictionApi({
    String? baseUrl,
    http.Client? client,
    this.timeout = const Duration(seconds: 30),
  }) : baseUrl = baseUrl ?? defaultApiBaseUrl(),
       _client = client ?? http.Client();

  @override
  Future<ForecastResult> fetchForecast({
    required DateTime date,
    required int horizonHours,
  }) async {
    final day =
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
    final uri = Uri.parse(
      '$baseUrl/forecast',
    ).replace(queryParameters: {'date': day, 'horizon_hours': '$horizonHours'});

    final http.Response response;
    try {
      response = await _client.get(uri).timeout(timeout);
    } on TimeoutException {
      throw PredictionApiException(
        'The forecast server at $baseUrl did not answer in time.',
        unreachable: true,
      );
    } catch (_) {
      throw PredictionApiException(
        'Could not reach the forecast server at $baseUrl.',
        unreachable: true,
      );
    }

    if (response.statusCode != 200) {
      throw PredictionApiException(_errorDetail(response));
    }

    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return ForecastResult.fromJson(body);
    } catch (_) {
      throw const PredictionApiException(
        'The forecast server sent a response the app could not read.',
      );
    }
  }

  /// FastAPI errors look like {"detail": "..."} or {"detail": [{"msg": ...}]}.
  static String _errorDetail(http.Response response) {
    try {
      final detail = (jsonDecode(response.body) as Map)['detail'];
      if (detail is String) return detail;
      if (detail is List && detail.isNotEmpty) {
        return detail.map((e) => (e as Map)['msg']).join('; ');
      }
    } catch (_) {
      // Fall through to the generic message.
    }
    return 'The forecast server returned an error (${response.statusCode}).';
  }

  @override
  void close() => _client.close();
}
