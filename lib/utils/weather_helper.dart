import 'package:flutter/material.dart';

class WeatherHelper {
  static String getDescription(int code) {
    if (code == 0) return 'Cerah';
    if (code == 1) return 'Cerah berawan';
    if (code == 2) return 'Berawan sebagian';
    if (code == 3) return 'Mendung';
    if (code == 45 || code == 48) return 'Berkabut';
    if (code >= 51 && code <= 57) return 'Gerimis';
    if (code >= 61 && code <= 67) return 'Hujan';
    if (code >= 71 && code <= 77) return 'Salju';
    if (code >= 80 && code <= 82) return 'Hujan lokal';
    if (code == 85 || code == 86) return 'Hujan salju';
    if (code >= 95) return 'Badai petir';
    return 'Kondisi bervariasi';
  }

  static IconData getIcon(int code, bool isDay) {
    if (code == 0) {
      return isDay ? Icons.wb_sunny_rounded : Icons.nightlight_round;
    }
    if (code <= 2) return Icons.wb_cloudy_rounded;
    if (code == 3) return Icons.cloud_rounded;
    if (code == 45 || code == 48) return Icons.foggy;
    if (code >= 51 && code <= 67) {
      return Icons.grain_rounded;
    }
    if (code >= 71 && code <= 77) {
      return Icons.ac_unit_rounded;
    }
    if (code >= 80 && code <= 82) {
      return Icons.water_drop_rounded;
    }
    if (code == 85 || code == 86) {
      return Icons.ac_unit_rounded;
    }
    if (code >= 95) return Icons.thunderstorm_rounded;
    return Icons.cloud_rounded;
  }

  static String formatDayName(DateTime date) {
    const weekdays = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    return weekdays[date.weekday - 1];
  }

  static String formatFullDate(DateTime date) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${formatDayName(date)}, ${date.day} ${months[date.month - 1]} ${date.year}';
  }

  static String getUvCategory(double uv) {
    if (uv <= 2) return 'Rendah';
    if (uv <= 5) return 'Sedang';
    if (uv <= 7) return 'Tinggi';
    if (uv <= 10) return 'Sangat Tinggi';
    return 'Ekstrem';
  }
}
