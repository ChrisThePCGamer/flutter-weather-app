class WeatherModel {
  final String cityName;
  final String description;
  final double tempCelsius;
  final double feelsLikeCelsius;
  final int humidity;
  final double windSpeedKmh;
  final int visibilityKm;

  WeatherModel({
    required this.cityName,
    required this.description,
    required this.tempCelsius,
    required this.feelsLikeCelsius,
    required this.humidity,
    required this.windSpeedKmh,
    required this.visibilityKm,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final weather = json['weather'][0];
    final main = json['main'];
    final wind = json['wind'];
    // visibility in metres; convert to km
    final visMeters = json['visibility'];
    return WeatherModel(
      cityName: json['name'],
      description: weather['description'],
      tempCelsius: (main['temp'] as num).toDouble(),
      feelsLikeCelsius: (main['feels_like'] as num).toDouble(),
      humidity: (main['humidity'] as num).toInt(),
      windSpeedKmh: ( (wind['speed'] as num).toDouble() * 3.6 ), // m/s → km/h
      visibilityKm: (visMeters is num ? (visMeters.toDouble()/1000).round() : 0),
    );
  }
}
