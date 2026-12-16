import 'package:flutter/material.dart';

import '../models/location_model.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../utils/weather_helper.dart';
import 'compare_cities_screen.dart';
import 'detail_weather_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _service = WeatherService();
  final TextEditingController _controller = TextEditingController(
    text: 'Malang',
  );

  late Future<WeatherResult> _weatherFuture;
  String _currentCity = 'Malang';

  @override
  void initState() {
    super.initState();
    _weatherFuture = _service.getCityWeather(_currentCity);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _searchCity([String? customCity]) {
    final city = (customCity ?? _controller.text).trim();

    if (city.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan nama kota terlebih dahulu.')),
      );
      return;
    }

    if (customCity != null) {
      _controller.text = customCity;
    }

    setState(() {
      _currentCity = city;
      _weatherFuture = _service.getCityWeather(city);
    });

    FocusScope.of(context).unfocus();
  }

  void _retry() {
    setState(() {
      _weatherFuture = _service.getCityWeather(_currentCity);
    });
  }

  Future<void> _openCompareCities() async {
    final selectedCity = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => const CompareCitiesScreen(),
      ),
    );

    if (selectedCity != null && selectedCity.isNotEmpty) {
      _searchCity(selectedCity);
    }
  }

  void _openDetailWeather(LocationModel location, DailyWeather day) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailWeatherScreen(
          location: location,
          dailyWeather: day,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            _retry();
            try {
              await _weatherFuture;
            } catch (_) {
              // Error ditampilkan oleh FutureBuilder.
            }
          },
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2878E5),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.cloud_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CuacaKita',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: colors.onSurface,
                          ),
                        ),
                        Text(
                          'Cuaca hari ini, lebih mudah dipahami',
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Tombol navigasi menuju halaman Cuaca Kota Populer
                  IconButton(
                    onPressed: _openCompareCities,
                    tooltip: 'Bandingkan cuaca kota populer',
                    icon: const Icon(Icons.location_city_rounded, size: 26),
                  ),
                  IconButton(
                    onPressed: widget.onToggleTheme,
                    tooltip: widget.isDarkMode
                        ? 'Aktifkan mode terang'
                        : 'Aktifkan mode gelap',
                    icon: Icon(
                      widget.isDarkMode
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      size: 26,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),

              // Pencarian kota
              TextField(
                controller: _controller,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _searchCity(),
                decoration: InputDecoration(
                  hintText: 'Cari kota, misalnya Surabaya',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    onPressed: () => _searchCity(),
                    tooltip: 'Cari kota',
                    icon: const Icon(Icons.arrow_forward_rounded),
                  ),
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // Loading, sukses, atau error dari API
              FutureBuilder<WeatherResult>(
                future: _weatherFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return _loadingView();
                  }

                  if (snapshot.hasError) {
                    return _errorView(snapshot.error.toString());
                  }

                  if (!snapshot.hasData) {
                    return _errorView('Data cuaca belum tersedia.');
                  }

                  return _weatherContent(snapshot.data!);
                },
              ),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  'Data cuaca dari Open-Meteo',
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _loadingView() {
    final colors = Theme.of(context).colorScheme;

    return Container(
      height: 300,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 18),
          Text(
            'Sedang mengambil data cuaca...',
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _errorView(String error) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_rounded, size: 58, color: Colors.orange),
          const SizedBox(height: 12),
          Text(
            'Oops, ada kendala!',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error.replaceFirst('Exception: ', ''),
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
    );
  }

  Widget _weatherContent(WeatherResult result) {
    final weather = result.weather;
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Kartu cuaca utama tetap biru agar kontras di kedua tema
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2878E5), Color(0xFF69B7FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      '${result.location.name}, '
                      '${result.location.country}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${weather.temperature.round()}°',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 76,
                            height: 1,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          WeatherHelper.getDescription(weather.weatherCode),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Terasa ${weather.feelsLike.round()}°C',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    WeatherHelper.getIcon(weather.weatherCode, weather.isDay),
                    size: 90,
                    color: Colors.white,
                  ),
                ],
              ),
              const SizedBox(height: 26),
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _weatherMetric(
                        Icons.water_drop_rounded,
                        'Kelembapan',
                        '${weather.humidity}%',
                      ),
                    ),
                    Container(width: 1, height: 42, color: Colors.white38),
                    Expanded(
                      child: _weatherMetric(
                        Icons.air_rounded,
                        'Angin',
                        '${weather.windSpeed.round()} km/j',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Prakiraan 5 Hari',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Ketuk hari untuk melihat detail per jam',
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...weather.forecast.map(
          (day) => _forecastCard(result.location, day),
        ),
      ],
    );
  }

  Widget _weatherMetric(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 23),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _forecastCard(LocationModel location, DailyWeather day) {
    final colors = Theme.of(context).colorScheme;

    final dayName = WeatherHelper.formatDayName(day.date);
    final date =
        '${day.date.day.toString().padLeft(2, '0')}/'
        '${day.date.month.toString().padLeft(2, '0')}';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openDetailWeather(location, day),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dayName,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      date,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                WeatherHelper.getIcon(day.weatherCode, true),
                color: const Color(0xFF69B7FF),
                size: 30,
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: Text(
                  WeatherHelper.getDescription(day.weatherCode),
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${day.maxTemperature.round()}° / '
                '${day.minTemperature.round()}°',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}