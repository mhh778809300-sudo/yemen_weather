import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/city_model.dart';
import '../models/weather_model.dart';

class WeatherService {
  static const String _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  Future<WeatherModel> fetchWeather(CityModel city) async {
    final uri = Uri.parse(
      '$_baseUrl?latitude=${city.latitude}&longitude=${city.longitude}'
      '&current=temperature_2m,relative_humidity_2m,apparent_temperature,is_day,weather_code,wind_speed_10m'
      '&hourly=temperature_2m,weather_code'
      '&daily=weather_code,temperature_2m_max,temperature_2m_min'
      '&timezone=auto',
    );

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return WeatherModel.fromJson(data);
    } else {
      throw Exception('فشل في جلب بيانات الطقس (${response.statusCode})');
    }
  }
}