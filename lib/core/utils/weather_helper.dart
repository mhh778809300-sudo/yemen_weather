import 'package:flutter/material.dart';

class WeatherHelper {
  static String getWeatherDescription(int code) {
    switch (code) {
      case 0:
        return 'سماء صافية';
      case 1:
      case 2:
      case 3:
        return 'غائم جزئياً';
      case 45:
      case 48:
        return 'ضباب';
      case 51:
      case 53:
      case 55:
        return 'رذاذ خفيف';
      case 61:
      case 63:
      case 65:
        return 'أمطار';
      case 80:
      case 81:
      case 82:
        return 'زخات مطر';
      case 95:
      case 96:
      case 99:
        return 'عواصف رعدية';
      default:
        return 'معتدل';
    }
  }

  static IconData getWeatherIcon(int code, {bool isDay = true}) {
    switch (code) {
      case 0:
        return isDay ? Icons.wb_sunny_rounded : Icons.nightlight_round;
      case 1:
      case 2:
        return isDay ? Icons.wb_cloudy_rounded : Icons.nights_stay_rounded;
      case 3:
        return Icons.cloud_rounded;
      case 45:
      case 48:
        return Icons.foggy;
      case 51:
      case 53:
      case 55:
      case 61:
      case 63:
      case 65:
      case 80:
      case 81:
      case 82:
        return Icons.water_drop_rounded;
      case 95:
      case 96:
      case 99:
        return Icons.thunderstorm_rounded;
      default:
        return Icons.wb_sunny_rounded;
    }
  }
}