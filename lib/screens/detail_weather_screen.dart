import 'package:flutter/material.dart';

import '../models/detail_weather_model.dart';
import '../models/location_model.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../utils/weather_helper.dart';

class DetailWeatherScreen extends StatefulWidget {
  final LocationModel location;
  final DailyWeather dailyWeather;

  const DetailWeatherScreen({
    super.key,
    required this.location,
    required this.dailyWeather,
  });

  @override
  State<DetailWeatherScreen> createState() => _DetailWeatherScreenState();
}

class _DetailWeatherScreenState extends State<DetailWeatherScreen> {
  final WeatherService _service = WeatherService();
  late Future<DetailWeatherModel> _detailFuture;

  @override
  void initState() {
    super.initState();
    _detailFuture = _service.getDailyDetail(
      widget.location,
      widget.dailyWeather.date,
    );
  }

  void _retry() {
    setState(() {
      _detailFuture = _service.getDailyDetail(
        widget.location,
        widget.dailyWeather.date,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Detail Prakiraan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
            Text(
              '${widget.location.name}, ${widget.location.country}',
              style: TextStyle(
                fontSize: 12,
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: FutureBuilder<DetailWeatherModel>(
        future: _detailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Memuat detail prakiraan per jam...',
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
                      'Gagal Memuat Detail',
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

          if (!snapshot.hasData) {
            return const Center(child: Text('Data detail tidak tersedia.'));
          }

          return _buildDetailContent(snapshot.data!);
        },
      ),
    );
  }

  Widget _buildDetailContent(DetailWeatherModel detail) {
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Header Ringkasan Hari Terpilih
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2878E5), Color(0xFF69B7FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      WeatherHelper.formatFullDate(detail.date),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${detail.maxTemp.round()}° / ${detail.minTemp.round()}°',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      WeatherHelper.getDescription(detail.weatherCode),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                WeatherHelper.getIcon(detail.weatherCode, true),
                size: 74,
                color: Colors.white,
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Grid Parameter Cuaca Harian
        Text(
          'Parameter Cuaca Harian',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: colors.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.55,
          children: [
            _metricCard(
              icon: Icons.wb_sunny_outlined,
              iconColor: Colors.orange,
              title: 'Indeks UV Maks',
              value:
                  '${detail.uvIndexMax.toStringAsFixed(1)} (${WeatherHelper.getUvCategory(detail.uvIndexMax)})',
            ),
            _metricCard(
              icon: Icons.water_drop_outlined,
              iconColor: Colors.blue,
              title: 'Curah Hujan',
              value: '${detail.precipitationSum.toStringAsFixed(1)} mm',
            ),
            _metricCard(
              icon: Icons.air_rounded,
              iconColor: Colors.teal,
              title: 'Angin Maksimal',
              value: '${detail.windSpeedMax.round()} km/j',
            ),
            _metricCard(
              icon: Icons.wb_twilight_rounded,
              iconColor: Colors.amber,
              title: 'Terbit / Terbenam',
              value: '${detail.sunrise} / ${detail.sunset}',
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Prakiraan Per Jam
        Text(
          'Prakiraan Per Jam',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: colors.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Suhu dan peluang hujan sepanjang hari',
          style: TextStyle(
            fontSize: 13,
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 145,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: detail.hourlyForecast.length,
            itemBuilder: (context, index) {
              final item = detail.hourlyForecast[index];
              final hourText = '${item.time.hour.toString().padLeft(2, '0')}:00';

              return Container(
                width: 84,
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      hourText,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    Icon(
                      WeatherHelper.getIcon(item.weatherCode, item.isDay),
                      color: const Color(0xFF2878E5),
                      size: 28,
                    ),
                    Text(
                      '${item.temperature.round()}°',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.water_drop,
                          size: 11,
                          color: Color(0xFF69B7FF),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${item.precipitationProbability}%',
                          style: TextStyle(
                            fontSize: 11,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _metricCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: iconColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}