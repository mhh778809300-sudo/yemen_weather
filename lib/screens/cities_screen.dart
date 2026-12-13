import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/yemen_cities.dart';
import '../models/city_model.dart';
import '../providers/weather_provider.dart';

class CitiesScreen extends StatefulWidget {
  const CitiesScreen({super.key});

  @override
  State<CitiesScreen> createState() => _CitiesScreenState();
}

class _CitiesScreenState extends State<CitiesScreen> {
  List<CityModel> _filteredCities = YemenCities.cities;

  void _filterCities(String query) {
    setState(() {
      _filteredCities = YemenCities.cities
          .where(
            (city) =>
                city.nameAr.contains(query.trim()) ||
                city.nameEn.toLowerCase().contains(query.trim().toLowerCase()),
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final weatherProvider = Provider.of<WeatherProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('اختر المحافظة أو المدينة'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: _filterCities,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'ابحث عن مدينة (مثلاً: صنعاء، عدن، إب...)',
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                filled: true,
                fillColor: Colors.white.withOpacity(0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: _filteredCities.length,
              separatorBuilder: (_, __) =>
                  Divider(color: Colors.white.withOpacity(0.1), height: 1),
              itemBuilder: (context, index) {
                final city = _filteredCities[index];
                final isSelected =
                    city.nameEn == weatherProvider.selectedCity.nameEn;

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 6,
                  ),
                  leading: Icon(
                    Icons.location_on_rounded,
                    color: isSelected ? Colors.amber : Colors.white70,
                  ),
                  title: Text(
                    city.nameAr,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  subtitle: Text(
                    city.nameEn,
                    style: const TextStyle(color: Colors.white54, fontSize: 13),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle, color: Colors.amber)
                      : null,
                  onTap: () {
                    weatherProvider.changeCity(city);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
