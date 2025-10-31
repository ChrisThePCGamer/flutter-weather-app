import 'dart:convert';
import 'dart:core';
import 'package:http/http.dart' as http;

import '../models/weather_model.dart';

class WeatherService {
  static const _apiKey = '0d4ed69ad3f455ba1c8b275c96fd3d53';
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

  Future<WeatherModel> getWeatherByCity(String city) async {
    final uri = Uri.parse('$_baseUrl?q=${Uri.encodeComponent(city)}&appid=$_apiKey&units=metric');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final map = json.decode(response.body) as Map<String, dynamic>;
      return WeatherModel.fromJson(map);
    } else {
      throw Exception('Failed to fetch weather for $city');
    }
  }
}
