import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

// Models
class Location {
  final String name;
  final double latitude;
  final double longitude;
  final String? country;

  Location({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.country,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      name: json['name'] ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      country: json['country'],
    );
  }

  String get displayName {
    if (country != null) return '$name, $country';
    return name;
  }
}

class HourlyForecast {
  final DateTime time;
  final double temperature;
  final int weatherCode;

  HourlyForecast({
    required this.time,
    required this.temperature,
    required this.weatherCode,
  });
}

class DailyForecast {
  final DateTime date;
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

class WeatherData {
  final double temperature;
  final double humidity;
  final double windSpeed;
  final int weatherCode;
  final List<HourlyForecast> hourlyForecast;
  final List<DailyForecast> dailyForecast;

  WeatherData({
    required this.temperature,
    required this.humidity,
    required this.windSpeed,
    required this.weatherCode,
    required this.hourlyForecast,
    required this.dailyForecast,
  });

  String get weatherDescription {
    if (weatherCode == 0) return 'Clear sky';
    if (weatherCode <= 3) return 'Partly cloudy';
    if (weatherCode <= 48) return 'Foggy';
    if (weatherCode <= 65) return 'Rain';
    if (weatherCode <= 75) return 'Snow';
    if (weatherCode >= 95) return 'Thunderstorm';
    return 'Unknown';
  }
}

// Weather Provider
class WeatherProvider extends ChangeNotifier {
  final Dio _dio = Dio();

  List<Location> _locations = [];
  WeatherData? _currentWeather;
  Location? _selectedLocation;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Location> get locations => _locations;
  WeatherData? get currentWeather => _currentWeather;
  Location? get selectedLocation => _selectedLocation;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Get current location
  // Future<Position?> getCurrentLocation() async {
  //   try {
  //     LocationPermission permission = await Geolocator.checkPermission();

  //     if (permission == LocationPermission.denied) {
  //       permission = await Geolocator.requestPermission();
  //     }

  //     if (permission == LocationPermission.denied ||
  //         permission == LocationPermission.deniedForever) {
  //       _error = 'Location permission denied';
  //       notifyListeners();
  //       return null;
  //     }

  //     return await Geolocator.getCurrentPosition();
  //   } catch (e) {
  //     _error = 'Failed to get location: $e';
  //     notifyListeners();
  //     return null;
  //   }
  // }

  // Get weather for current location

  // Future<void> getWeatherForCurrentLocation() async {
  //   final position = await getCurrentLocation();
  //   if (position == null) return;

  //   final location = Location(
  //     name: 'Current Location',
  //     latitude: position.latitude,
  //     longitude: position.longitude,
  //   );

  //   await getWeatherForLocation(location);
  // }

  // Search locations
  Future<void> searchLocations(String query) async {
    if (query.isEmpty) {
      _locations = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _dio.get(
        'https://geocoding-api.open-meteo.com/v1/search',
        queryParameters: {'name': query, 'count': 10},
      );

      if (response.data['results'] != null) {
        _locations = (response.data['results'] as List)
            .map((json) => Location.fromJson(json))
            .toList();
      } else {
        _locations = [];
      }
    } catch (e) {
      _error = 'Search failed: $e';
      _locations = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get weather for location
  Future<void> getWeatherForLocation(Location location) async {
    _selectedLocation = location;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _dio.get(
        'https://api.open-meteo.com/v1/forecast',
        queryParameters: {
          'latitude': location.latitude,
          'longitude': location.longitude,
          'current':
              'temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code',
          'hourly': 'temperature_2m,weather_code',
          'daily': 'temperature_2m_max,temperature_2m_min,weather_code',
          'timezone': 'auto',
          'forecast_days': 7,
        },
      );

      final current = response.data['current'];
      final hourly = response.data['hourly'];
      final daily = response.data['daily'];

      // Parse hourly forecast (next 24 hours)
      final hourlyForecast = <HourlyForecast>[];
      if (hourly != null) {
        final times = hourly['time'] as List;
        final temps = hourly['temperature_2m'] as List;
        final codes = hourly['weather_code'] as List;

        for (int i = 0; i < times.length && i < 24; i++) {
          hourlyForecast.add(HourlyForecast(
            time: DateTime.parse(times[i]),
            temperature: (temps[i] as num).toDouble(),
            weatherCode: (codes[i] as num).toInt(),
          ));
        }
      }

      // Parse daily forecast (7 days)
      final dailyForecast = <DailyForecast>[];
      if (daily != null) {
        final dates = daily['time'] as List;
        final maxTemps = daily['temperature_2m_max'] as List;
        final minTemps = daily['temperature_2m_min'] as List;
        final codes = daily['weather_code'] as List;

        for (int i = 0; i < dates.length; i++) {
          dailyForecast.add(DailyForecast(
            date: DateTime.parse(dates[i]),
            maxTemp: (maxTemps[i] as num).toDouble(),
            minTemp: (minTemps[i] as num).toDouble(),
            weatherCode: (codes[i] as num).toInt(),
          ));
        }
      }

      _currentWeather = WeatherData(
        temperature: (current['temperature_2m'] as num).toDouble(),
        humidity: (current['relative_humidity_2m'] as num).toDouble(),
        windSpeed: (current['wind_speed_10m'] as num).toDouble(),
        weatherCode: (current['weather_code'] as num).toInt(),
        hourlyForecast: hourlyForecast,
        dailyForecast: dailyForecast,
      );
    } catch (e) {
      _error = 'Failed to get weather: $e';
      _currentWeather = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear weather
  void clearWeather() {
    _currentWeather = null;
    _selectedLocation = null;
    notifyListeners();
  }

  // Clear all
  void clearAll() {
    _locations = [];
    _currentWeather = null;
    _selectedLocation = null;
    _error = null;
    notifyListeners();
  }
}
