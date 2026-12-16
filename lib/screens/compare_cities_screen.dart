import 'package:flutter/material.dart';

import '../services/weather_service.dart';
import '../utils/weather_helper.dart';

class CompareCitiesScreen extends StatefulWidget {
  const CompareCitiesScreen({super.key});

  @override
  State<CompareCitiesScreen> createState() => _CompareCitiesScreenState();
}

class _CompareCitiesScreenState extends State<CompareCitiesScreen> {
  final WeatherService _service = WeatherService();
  final List<String> _defaultCities = [
    'Malang',
    'Surabaya',
    'Jakarta',
    'Bandung',
    'Denpasar',
  ];

  late Future<List<WeatherResult>> _citiesFuture;

  @override
  void initState() {
    super.initState();
    _citiesFuture = _service.getMultipleCitiesWeather(_defaultCities);
  }

  void _retry() {
    setState(() {
      _citiesFuture = _service.getMultipleCitiesWeather(_defaultCities);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Cuaca Kota Populer',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: colors.onSurface,
          ),
        ),
      ),
      body: FutureBuilder<List<WeatherResult>>(
        future: _citiesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Mengambil data cuaca berbagai kota...',
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 58,
                      color: Colors.orange,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Gagal Memuat Daftar Kota',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error.toString().replaceFirst('Exception: ', ''),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _retry,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Data kota tidak tersedia.'));
          }

          final results = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: results.length,
            itemBuilder: (context, index) {
              final item = results[index];
              final weather = item.weather;

              return GestureDetector(
                onTap: () {
                  // Mengembalikan nama kota ke HomeScreen saat kartu dipilih
                  Navigator.pop(context, item.location.name);
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.location.name,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: colors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${WeatherHelper.getDescription(weather.weatherCode)} • Kelembapan ${weather.humidity}%',
                              style: TextStyle(
                                fontSize: 13,
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        WeatherHelper.getIcon(
                          weather.weatherCode,
                          weather.isDay,
                        ),
                        size: 36,
                        color: const Color(0xFF2878E5),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        '${weather.temperature.round()}°',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w400,
                          color: colors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
