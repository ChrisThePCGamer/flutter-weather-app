// lib/providers/weather_provider.dart
import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../models/forecast_model.dart';
import '../services/weather_service.dart';
import '../services/forecast_service.dart';

enum ForecastInterval {
  threeHour,
  sixHour,
  twelveHour,
}

class WeatherProvider with ChangeNotifier {
  final WeatherService _weatherService = WeatherService();
  final ForecastService _forecastService = ForecastService();

  WeatherModel? _weather;
  List<Forecast> _forecastList = [];

  bool _isLoading = false;
  String _selectedCity = 'Angeles City';

  ForecastInterval _interval = ForecastInterval.threeHour;
  Forecast? _selectedForecast;

  WeatherModel? get weather => _weather;
  List<Forecast> get forecastList => _forecastList;
  ForecastInterval get interval => _interval;
  Forecast? get selectedForecast => _selectedForecast;
  bool get isLoading => _isLoading;
  String get selectedCity => _selectedCity;

  void setCity(String city) {
    _selectedCity = city;
    _selectedForecast = null;
    fetchWeather();
  }

  void setInterval(ForecastInterval interval) {
    _interval = interval;
    _selectedForecast = null;
    notifyListeners();
  }

  void setSelectedForecast(Forecast forecast) {
    _selectedForecast = forecast;
    notifyListeners();
  }

  Future<void> fetchWeather() async {
    _isLoading = true;
    notifyListeners();
    try {
      _weather = await _weatherService.getWeatherByCity(_selectedCity);
      _forecastList = await _forecastService.getForecastByCity(_selectedCity);
    } catch (e) {
      _weather = null;
      _forecastList = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Forecast> get groupedForecast {
    if (_interval == ForecastInterval.threeHour) return _forecastList;
    final int step = _interval == ForecastInterval.sixHour ? 2 : 4;
    List<Forecast> grouped = [];
    for (int i = 0; i < _forecastList.length; i += step) {
      grouped.add(_forecastList[i]);
    }
    return grouped;
  }
}
