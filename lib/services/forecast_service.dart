import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/forecast_model.dart';

class ForecastService {
  static const _apiKey = '0d4ed69ad3f455ba1c8b275c96fd3d53'; // using your existing key
  static const String _baseUrl = 'api.openweathermap.org';

  Future<List<Forecast>> getForecastByCity(String city) async {
    final uri = Uri.https(_baseUrl, '/data/2.5/forecast', {
      'q': city,
      'appid': _apiKey,
      'units': 'metric',
    });

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final jsonBody = json.decode(response.body);
      final List<dynamic> list = jsonBody['list'];
      return list.map((e) => Forecast.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load forecast data: ${response.statusCode}');
    }
  }
}
