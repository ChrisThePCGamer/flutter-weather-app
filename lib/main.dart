import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import 'providers/weather_provider.dart';
import 'models/weather_model.dart';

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

    final dateString = DateFormat('EEEE, MMMM d, y').format(DateTime.now());

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // City dropdown
              DropdownButtonFormField<String>(
                initialValue: provider.selectedCity,
                decoration: const InputDecoration(
                  filled: true,
                  fillColor: Color(0xFF1E1E38),
                  hintText: 'Select city',
                ),
                items: _cities.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (value) {
                  if (value != null) {
                    provider.setCity(value);
                  }
                },
              ),
              const SizedBox(height: 24),
              // If loading show loader
              if (provider.isLoading)
                const Expanded(child: Center(child: CircularProgressIndicator()))
              else if (weather != null)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        weather.cityName,
                        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateString,
                        style: const TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      const SizedBox(height: 32),
                      // Icon placeholder (you can swap for actual icon)
                      const Icon(Icons.cloud, size: 80, color: Colors.white),
                      const SizedBox(height: 16),
                      Text(
                        '${weather.tempCelsius.round()}°',
                        style: const TextStyle(fontSize: 72, fontWeight: FontWeight.w300),
                      ),
                      Text(
                        weather.description.capitalize(),
                        style: const TextStyle(fontSize: 20, color: Colors.white70),
                      ),
                      const Spacer(),
                      // Info cards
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
            Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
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
