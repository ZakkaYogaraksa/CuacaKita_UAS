import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/location_model.dart';
import '../models/weather_model.dart';

class WeatherService {
  Future<LocationModel> searchCity(String city) async {
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': city,
      'count': '1',
      'language': 'id',
      'format': 'json',
    });

    final response = await http.get(uri).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception(
        'Pencarian kota gagal. Kode HTTP: ${response.statusCode}',
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final results = json['results'] as List<dynamic>?;

    if (results == null || results.isEmpty) {
      throw Exception('Kota "$city" tidak ditemukan. Coba nama kota lain.');
    }

    return LocationModel.fromJson(results.first as Map<String, dynamic>);
  }

  Future<WeatherModel> getWeather(LocationModel location) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': location.latitude.toString(),
      'longitude': location.longitude.toString(),
      'current':
          'temperature_2m,relative_humidity_2m,apparent_temperature,'
          'is_day,weather_code,wind_speed_10m',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
      'timezone': 'auto',
      'forecast_days': '5',
    });

    final response = await http.get(uri).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mengambil data cuaca. Kode HTTP: ${response.statusCode}',
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return WeatherModel.fromJson(json);
  }

  Future<WeatherResult> getCityWeather(String city) async {
    final location = await searchCity(city);
    final weather = await getWeather(location);

    return WeatherResult(location: location, weather: weather);
  }
}

class WeatherResult {
  final LocationModel location;
  final WeatherModel weather;

  const WeatherResult({required this.location, required this.weather});
}
