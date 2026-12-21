import 'dart:convert';

import 'package:http/http.dart' as http;

class CityLocation {
  final String name;
  final String country;
  final double latitude;
  final double longitude;

  const CityLocation({
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
  });

  String get displayName => country.isEmpty ? name : '$name, $country';
}

class CurrentWeather {
  final double temperature;
  final int humidity;
  final int code;
  final double windSpeed;

  const CurrentWeather({
    required this.temperature,
    required this.humidity,
    required this.code,
    required this.windSpeed,
  });

  String get condition {
    if (code == 0) return 'Clear';
    if (code <= 3) return 'Cloudy';
    if (code <= 48) return 'Fog';
    if (code <= 57) return 'Drizzle';
    if (code <= 67) return 'Rain';
    if (code <= 77) return 'Snow';
    if (code <= 82) return 'Showers';
    if (code <= 86) return 'Snow showers';
    if (code <= 99) return 'Thunderstorm';
    return 'Weather';
  }

  String get icon {
    if (code == 0) return '☀️';
    if (code <= 3) return '☁️';
    if (code <= 48) return '🌫️';
    if (code <= 57) return '🌦️';
    if (code <= 67 || (code >= 80 && code <= 82)) return '🌧️';
    if (code <= 77 || (code >= 85 && code <= 86)) return '❄️';
    if (code <= 99) return '⛈️';
    return '🌤️';
  }
}

class WeatherService {
  static const _forecastEndpoint =
      'https://api.open-meteo.com/v1/forecast';
  static const _geocodingEndpoint =
      'https://geocoding-api.open-meteo.com/v1/search';

  final http.Client _client;

  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  Future<CurrentWeather> fetchCurrentWeather(
    double latitude,
    double longitude,
  ) async {
    final uri = Uri.parse(_forecastEndpoint).replace(queryParameters: {
      'latitude': '$latitude',
      'longitude': '$longitude',
      'current': 'temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m',
    });
    final response = await _client.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Weather service returned ${response.statusCode}.');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final current = data['current'] as Map<String, dynamic>?;
    if (current == null) {
      throw const FormatException('Weather data was missing.');
    }
    return CurrentWeather(
      temperature: (current['temperature_2m'] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).toInt(),
      code: (current['weather_code'] as num).toInt(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
    );
  }

  Future<List<CityLocation>> searchCities(String name) async {
    final uri = Uri.parse(_geocodingEndpoint).replace(queryParameters: {
      'name': name,
      'count': '5',
      'language': 'en',
      'format': 'json',
    });
    final response = await _client.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('City search returned ${response.statusCode}.');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final results = data['results'] as List<dynamic>? ?? const [];
    return results.map((item) {
      final city = item as Map<String, dynamic>;
      return CityLocation(
        name: city['name'] as String,
        country: city['country'] as String? ?? '',
        latitude: (city['latitude'] as num).toDouble(),
        longitude: (city['longitude'] as num).toDouble(),
      );
    }).toList();
  }

  void close() => _client.close();
}
