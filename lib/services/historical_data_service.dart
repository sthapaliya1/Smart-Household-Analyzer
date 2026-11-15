import 'dart:convert';
import 'package:http/http.dart' as http;

class HistoricalDataService {
  final String baseUrl;

  HistoricalDataService({required this.baseUrl});

  Future<Map<String, dynamic>> _get(
    String endpoint,
    Map<String, String> parameters,
  ) async {
    final uri = Uri.parse(
      '$baseUrl$endpoint',
    ).replace(queryParameters: parameters);

    final response = await http.get(uri).timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw Exception(
        'Historical data request failed '
        '(${response.statusCode}): ${response.body}',
      );
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getDailySummary(String date) {
    return _get('/history/day', {'date': date});
  }

  Future<Map<String, dynamic>> getDailyHistory({
    required String startDate,
    required String endDate,
  }) {
    return _get('/history/daily', {
      'start_date': startDate,
      'end_date': endDate,
    });
  }

  Future<Map<String, dynamic>> getPredictionHistory(String date) {
    return _get('/history/prediction-input', {'date': date});
  }
}
