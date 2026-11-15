import 'dart:convert';
import 'package:http/http.dart' as http;

class PredictionService {
  final String baseUrl;

  PredictionService({required this.baseUrl});

  Future<Map<String, dynamic>> getPrediction({
    required List<double> history,
    required String lastTimestamp,
    required String duration,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/predict'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'history': history,
            'last_timestamp': lastTimestamp,
            'duration': duration,
          }),
        )
        .timeout(const Duration(seconds: 180));

    if (response.statusCode != 200) {
      throw Exception(
        'Prediction failed (${response.statusCode}): '
        '${response.body}',
      );
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
