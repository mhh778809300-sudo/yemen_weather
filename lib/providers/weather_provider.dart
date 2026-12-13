import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/yemen_cities.dart';
import '../models/city_model.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

class WeatherProvider with ChangeNotifier {
  final WeatherService _weatherService = WeatherService();

  CityModel _selectedCity = YemenCities.cities.first; // صنعاء كمدينة افتراضية
  WeatherModel? _weather;
  bool _isLoading = false;
  String? _errorMessage;

  CityModel get selectedCity => _selectedCity;
  WeatherModel? get weather => _weather;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  WeatherProvider() {
    _loadSavedCityAndFetch();
  }

  // استرجاع المدينة المحفوظة عند تشغيل التطبيق وجلب طقسها
  Future<void> _loadSavedCityAndFetch() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCityName = prefs.getString('selected_city_en');

    if (savedCityName != null) {
      _selectedCity = YemenCities.cities.firstWhere(
        (city) => city.nameEn == savedCityName,
        orElse: () => YemenCities.cities.first,
      );
    }
    await fetchWeatherForCurrentCity();
  }

  // جلب بيانات الطقس للمدينة الحالية
  Future<void> fetchWeatherForCurrentCity() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _weather = await _weatherService.fetchWeather(_selectedCity);
    } catch (e) {
      _errorMessage =
          'تعذر الاتصال بالخادم، تأكد من اتصالك بالإنترنت وحاول مجدداً.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // تغيير المدينة وحفظها في ذاكرة الهاتف
  Future<void> changeCity(CityModel newCity) async {
    if (_selectedCity.nameEn == newCity.nameEn && _weather != null) return;

    _selectedCity = newCity;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_city_en', newCity.nameEn);

    await fetchWeatherForCurrentCity();
  }
}
