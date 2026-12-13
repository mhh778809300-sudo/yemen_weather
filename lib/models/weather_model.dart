class WeatherModel {
  final double currentTemp;
  final double apparentTemp;
  final int humidity;
  final double windSpeed;
  final int weatherCode;
  final bool isDay;
  final List<DailyForecast> dailyForecasts;
  final List<HourlyForecast> hourlyForecasts;

  WeatherModel({
    required this.currentTemp,
    required this.apparentTemp,
    required this.humidity,
    required this.windSpeed,
    required this.weatherCode,
    required this.isDay,
    required this.dailyForecasts,
    required this.hourlyForecasts,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final current = json['current'];
    final daily = json['daily'];
    final hourly = json['hourly'];

    List<DailyForecast> dailyList = [];
    final dates = daily['time'] as List<dynamic>;
    final maxTemps = daily['temperature_2m_max'] as List<dynamic>;
    final minTemps = daily['temperature_2m_min'] as List<dynamic>;
    final dailyCodes = daily['weather_code'] as List<dynamic>;

    for (int i = 0; i < dates.length; i++) {
      dailyList.add(
        DailyForecast(
          date: dates[i],
          maxTemp: (maxTemps[i] as num).toDouble(),
          minTemp: (minTemps[i] as num).toDouble(),
          weatherCode: dailyCodes[i] as int,
        ),
      );
    }

    List<HourlyForecast> hourlyList = [];
    final hourlyTimes = hourly['time'] as List<dynamic>;
    final hourlyTemps = hourly['temperature_2m'] as List<dynamic>;
    final hourlyCodes = hourly['weather_code'] as List<dynamic>;

    for (int i = 0; i < 24 && i < hourlyTimes.length; i++) {
      hourlyList.add(
        HourlyForecast(
          time: hourlyTimes[i],
          temp: (hourlyTemps[i] as num).toDouble(),
          weatherCode: hourlyCodes[i] as int,
        ),
      );
    }

    return WeatherModel(
      currentTemp: (current['temperature_2m'] as num).toDouble(),
      apparentTemp: (current['apparent_temperature'] as num).toDouble(),
      humidity: current['relative_humidity_2m'] as int,
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      weatherCode: current['weather_code'] as int,
      isDay: current['is_day'] == 1,
      dailyForecasts: dailyList,
      hourlyForecasts: hourlyList,
    );
  }
}

class DailyForecast {
  final String date;
  final double maxTemp;
  final double minTemp;
  final int weatherCode;

  DailyForecast({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.weatherCode,
  });
}

class HourlyForecast {
  final String time;
  final double temp;
  final int weatherCode;

  HourlyForecast({
    required this.time,
    required this.temp,
    required this.weatherCode,
  });
}