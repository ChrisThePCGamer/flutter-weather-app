// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import 'providers/weather_provider.dart';
import 'models/weather_model.dart';
import 'models/forecast_model.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => WeatherProvider()..fetchWeather(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0E0E20),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const WeatherScreen(),
    );
  }
}

class WeatherScreen extends StatelessWidget {
  const WeatherScreen({super.key});

  static const _cities = [
    'Angeles City',
    'Manila',
    'Cebu',
    'Davao',
    'Baguio',
    'Quezon City',
    'Makati',
    'Iloilo',
    'Cagayan de Oro',
    'Taguig',
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();
    final WeatherModel? weather = provider.weather;
    final List<Forecast> forecastList = provider.groupedForecast;

    final dateString = DateFormat('EEEE, MMMM d, y').format(DateTime.now());

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                value: provider.selectedCity,
                decoration: const InputDecoration(
                  filled: true,
                  fillColor: Color(0xFF1E1E38),
                  hintText: 'Select city',
                ),
                items: _cities
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    provider.setCity(value);
                  }
                },
              ),
              const SizedBox(height: 24),
              if (provider.isLoading)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (weather != null)
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          weather.cityName,
                          style:
                              const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dateString,
                          style:
                              const TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                        const SizedBox(height: 32),
                        const Icon(Icons.cloud, size: 80, color: Colors.white),
                        const SizedBox(height: 16),
                        Text(
                          '${weather.tempCelsius.round()}°',
                          style:
                              const TextStyle(fontSize: 72, fontWeight: FontWeight.w300),
                        ),
                        Text(
                          weather.description.capitalize(),
                          style:
                              const TextStyle(fontSize: 20, color: Colors.white70),
                        ),
                        const SizedBox(height: 24),

                        if (forecastList.isNotEmpty) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Forecast",
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              DropdownButton<ForecastInterval>(
                                value: provider.interval,
                                dropdownColor: const Color(0xFF1E1E38),
                                style: const TextStyle(color: Colors.white),
                                underline: const SizedBox(),
                                items: const [
                                  DropdownMenuItem(
                                    value: ForecastInterval.threeHour,
                                    child: Text('3‑Hour'),
                                  ),
                                  DropdownMenuItem(
                                    value: ForecastInterval.sixHour,
                                    child: Text('6‑Hour'),
                                  ),
                                  DropdownMenuItem(
                                    value: ForecastInterval.twelveHour,
                                    child: Text('12‑Hour'),
                                  ),
                                ],
                                onChanged: (value) {
                                  if (value != null) {
                                    provider.setInterval(value);
                                  }
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 130,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: forecastList.length,
                              itemBuilder: (context, index) {
                                final f = forecastList[index];
                                final time =
                                    DateFormat('E ha').format(f.dateTime);
                                final iconUrl =
                                    'https://openweathermap.org/img/wn/${f.iconCode}@2x.png';

                                return GestureDetector(
                                  onTap: () => provider.setSelectedForecast(f),
                                  child: Container(
                                    width: 100,
                                    margin: const EdgeInsets.symmetric(horizontal: 6),
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1E1E38),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: provider.selectedForecast == f
                                            ? Colors.blueAccent
                                            : Colors.transparent,
                                        width: 2,
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(time,
                                            style: const TextStyle(
                                                fontSize: 14,
                                                color: Colors.white70)),
                                        Image.network(iconUrl, width: 40, height: 40),
                                        Text('${f.temp.round()}°',
                                            style: const TextStyle(fontSize: 16)),
                                        Text(
                                          f.description.capitalize(),
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.white54),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],

                        if (provider.selectedForecast != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E1E38),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  DateFormat('EEEE, MMM d • h:mm a')
                                      .format(provider.selectedForecast!.dateTime),
                                  style: const TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 12),
                                _DetailRow(
                                    label: "Feels Like",
                                    value:
                                        '${provider.selectedForecast!.feelsLike.round()}°'),
                                _DetailRow(
                                    label: "Humidity",
                                    value:
                                        '${provider.selectedForecast!.humidity}%'),
                                _DetailRow(
                                    label: "Wind",
                                    value:
                                        '${provider.selectedForecast!.windSpeed.round()} km/h'),
                                _DetailRow(
                                    label: "Pressure",
                                    value:
                                        '${provider.selectedForecast!.pressure} hPa'),
                                _DetailRow(
                                    label: "Condition",
                                    value: provider.selectedForecast!
                                        .description.capitalize()),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _InfoCard(
                              label: 'Humidity',
                              value: '${weather.humidity}%',
                              icon: Icons.opacity,
                            ),
                            _InfoCard(
                              label: 'Wind',
                              value: '${weather.windSpeedKmh.round()} km/h',
                              icon: Icons.air,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _InfoCard(
                              label: 'Feels Like',
                              value: '${weather.feelsLikeCelsius.round()}°',
                              icon: Icons.thermostat,
                            ),
                            _InfoCard(
                              label: 'Visibility',
                              value: '${weather.visibilityKm} km',
                              icon: Icons.remove_red_eye,
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => provider.fetchWeather(),
                            child: const Text('Refresh Weather'),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                const Expanded(child: Center(child: Text('Weather data unavailable'))),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InfoCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E38),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white54),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 4),
            Text(value,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1);
  }
}
