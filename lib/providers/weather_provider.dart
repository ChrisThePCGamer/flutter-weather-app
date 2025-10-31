import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

class WeatherProvider with ChangeNotifier {
  final WeatherService _weatherService = WeatherService();

  WeatherModel? _weather;
  bool _isLoading = false;
  String _selectedCity = 'Angeles City';

  WeatherModel? get weather => _weather;
  bool get isLoading => _isLoading;
  String get selectedCity => _selectedCity;

  void setCity(String city) {
    _selectedCity = city;
    fetchWeather();
  }

  Future<void> fetchWeather() async {
    _isLoading = true;
    notifyListeners();
    try {
      final result = await _weatherService.getWeatherByCity(_selectedCity);
      _weather = result;
    } catch (e) {
      // handle error (could expose to UI)
      _weather = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
