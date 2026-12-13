import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';
import '../core/utils/weather_helper.dart';
import '../providers/weather_provider.dart';
import 'cities_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _getArabicDayName(String dateStr) {
    final date = DateTime.parse(dateStr);
    const days = {
      1: 'الإثنين',
      2: 'الثلاثاء',
      3: 'الأربعاء',
      4: 'الخميس',
      5: 'الجمعة',
      6: 'السبت',
      7: 'الأحد',
    };
    return days[date.weekday] ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WeatherProvider>(
      builder: (context, provider, _) {
        final isDay = provider.weather?.isDay ?? true;

        return Scaffold(
          body: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDay
                    ? [const Color(0xFF1E88E5), const Color(0xFF0D47A1)]
                    : [const Color(0xFF1E293B), const Color(0xFF0F172A)],
              ),
            ),
            child: SafeArea(child: _buildBody(context, provider)),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, WeatherProvider provider) {
    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (provider.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                size: 64,
                color: Colors.white70,
              ),
              const SizedBox(height: 16),
              Text(
                provider.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => provider.fetchWeatherForCurrentCity(),
                icon: const Icon(Icons.refresh),
                label: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }

    final weather = provider.weather;
    if (weather == null) return const SizedBox();

    return RefreshIndicator(
      onRefresh: () => provider.fetchWeatherForCurrentCity(),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CitiesScreen()),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      color: Colors.amber,
                      size: 26,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      provider.selectedCity.nameAr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Icon(Icons.keyboard_arrow_down, color: Colors.white),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => provider.fetchWeatherForCurrentCity(),
                icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                tooltip: 'تحديث',
              ),
            ],
          ),
          const SizedBox(height: 24),
          Column(
            children: [
              Icon(
                WeatherHelper.getWeatherIcon(
                  weather.weatherCode,
                  isDay: weather.isDay,
                ),
                size: 85,
                color: Colors.amberAccent,
              ),
              const SizedBox(height: 8),
              Text(
                '${weather.currentTemp.round()}°C',
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                WeatherHelper.getWeatherDescription(weather.weatherCode),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'المحسوسة ${weather.apparentTemp.round()}° | العظمى ${weather.dailyForecasts.first.maxTemp.round()}° الصغرى ${weather.dailyForecasts.first.minTemp.round()}°',
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoItem(
                  Icons.water_drop_outlined,
                  'الرطوبة',
                  '${weather.humidity}%',
                ),
                Container(width: 1, height: 40, color: Colors.white24),
                _buildInfoItem(
                  Icons.air_rounded,
                  'سرعة الرياح',
                  '${weather.windSpeed} كم/س',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'توقعات الساعات القادمة',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 115,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: weather.hourlyForecasts.length,
              itemBuilder: (context, index) {
                final hour = weather.hourlyForecasts[index];
                final time = DateFormat(
                  'HH:mm',
                ).format(DateTime.parse(hour.time));

                return Container(
                  width: 75,
                  margin: const EdgeInsets.only(left: 10),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        time,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                      Icon(
                        WeatherHelper.getWeatherIcon(hour.weatherCode),
                        color: Colors.amberAccent,
                        size: 26,
                      ),
                      Text(
                        '${hour.temp.round()}°',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'توقعات 7 أيام',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: weather.dailyForecasts.map((day) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: 85,
                        child: Text(
                          _getArabicDayName(day.date),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Icon(
                        WeatherHelper.getWeatherIcon(day.weatherCode),
                        color: Colors.amberAccent,
                        size: 24,
                      ),
                      Row(
                        children: [
                          Text(
                            '${day.maxTemp.round()}°',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '${day.minTemp.round()}°',
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 26),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
