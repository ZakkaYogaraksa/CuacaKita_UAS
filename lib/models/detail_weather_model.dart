class HourlyWeather {
  final DateTime time;
  final double temperature;
  final int precipitationProbability;
  final int weatherCode;
  final bool isDay;

  const HourlyWeather({
    required this.time,
    required this.temperature,
    required this.precipitationProbability,
    required this.weatherCode,
    required this.isDay,
  });
}

class DetailWeatherModel {
  final DateTime date;
  final double maxTemp;
  final double minTemp;
  final int weatherCode;
  final double uvIndexMax;
  final double precipitationSum;
  final double windSpeedMax;
  final String sunrise;
  final String sunset;
  final List<HourlyWeather> hourlyForecast;

  const DetailWeatherModel({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.weatherCode,
    required this.uvIndexMax,
    required this.precipitationSum,
    required this.windSpeedMax,
    required this.sunrise,
    required this.sunset,
    required this.hourlyForecast,
  });

  factory DetailWeatherModel.fromJson(Map<String, dynamic> json) {
    final daily = json['daily'] as Map<String, dynamic>;
    final hourly = json['hourly'] as Map<String, dynamic>;

    final sunriseRaw = (daily['sunrise'] as List<dynamic>).first as String;
    final sunsetRaw = (daily['sunset'] as List<dynamic>).first as String;

    // Mengambil bagian jam:menit (HH:mm) dari format ISO "2026-12-16T05:18"
    final sunriseTime = sunriseRaw.contains('T')
        ? sunriseRaw.split('T')[1]
        : sunriseRaw;
    final sunsetTime = sunsetRaw.contains('T')
        ? sunsetRaw.split('T')[1]
        : sunsetRaw;

    final hourlyTimes = hourly['time'] as List<dynamic>;
    final hourlyTemps = hourly['temperature_2m'] as List<dynamic>;
    final hourlyProbs = hourly['precipitation_probability'] as List<dynamic>;
    final hourlyCodes = hourly['weather_code'] as List<dynamic>;
    final hourlyIsDay = hourly['is_day'] as List<dynamic>;

    final hourlyList = <HourlyWeather>[];
    for (var i = 0; i < hourlyTimes.length; i++) {
      hourlyList.add(
        HourlyWeather(
          time: DateTime.parse(hourlyTimes[i] as String),
          temperature: (hourlyTemps[i] as num).toDouble(),
          precipitationProbability: (hourlyProbs[i] as num?)?.toInt() ?? 0,
          weatherCode: (hourlyCodes[i] as num).toInt(),
          isDay: (hourlyIsDay[i] as num).toInt() == 1,
        ),
      );
    }

    return DetailWeatherModel(
      date: DateTime.parse((daily['time'] as List<dynamic>).first as String),
      maxTemp: ((daily['temperature_2m_max'] as List<dynamic>).first as num)
          .toDouble(),
      minTemp: ((daily['temperature_2m_min'] as List<dynamic>).first as num)
          .toDouble(),
      weatherCode: ((daily['weather_code'] as List<dynamic>).first as num)
          .toInt(),
      uvIndexMax:
          ((daily['uv_index_max'] as List<dynamic>).first as num?)?.toDouble() ??
              0.0,
      precipitationSum:
          ((daily['precipitation_sum'] as List<dynamic>).first as num?)
                  ?.toDouble() ??
              0.0,
      windSpeedMax:
          ((daily['wind_speed_10m_max'] as List<dynamic>).first as num?)
                  ?.toDouble() ??
              0.0,
      sunrise: sunriseTime,
      sunset: sunsetTime,
      hourlyForecast: hourlyList,
    );
  }
}