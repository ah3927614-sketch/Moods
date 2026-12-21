import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/weather_service.dart';
import '../theme/app_theme.dart';

class WeatherPill extends StatefulWidget {
  const WeatherPill({super.key});

  @override
  State<WeatherPill> createState() => _WeatherPillState();
}

class _WeatherPillState extends State<WeatherPill> {
  static const _nameKey = 'weather_location_name';
  static const _latitudeKey = 'weather_location_latitude';
  static const _longitudeKey = 'weather_location_longitude';

  final WeatherService _weatherService = WeatherService();
  CityLocation? _location;
  CurrentWeather? _weather;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _restoreLocation();
  }

  Future<void> _restoreLocation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final name = prefs.getString(_nameKey);
      final latitude = prefs.getDouble(_latitudeKey);
      final longitude = prefs.getDouble(_longitudeKey);
      if (name != null && latitude != null && longitude != null) {
        final location = CityLocation(
          name: name,
          country: '',
          latitude: latitude,
          longitude: longitude,
        );
        if (mounted) setState(() => _location = location);
        final weather =
            await _weatherService.fetchCurrentWeather(latitude, longitude);
        if (mounted) {
          setState(() {
            _location = location;
            _weather = weather;
          });
        }
      }
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveLocation(CityLocation location) async {
    final weather = await _weatherService.fetchCurrentWeather(
      location.latitude,
      location.longitude,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, location.name);
    await prefs.setDouble(_latitudeKey, location.latitude);
    await prefs.setDouble(_longitudeKey, location.longitude);
    if (!mounted) return;
    setState(() {
      _location = location;
      _weather = weather;
      _error = null;
    });
  }

  void _openLocationSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: const Color(0xFF131926),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _WeatherLocationSheet(
        weatherService: _weatherService,
        onLocationSelected: _saveLocation,
        currentError: _error,
      ),
    );
  }

  @override
  void dispose() {
    _weatherService.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final weather = _weather;
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Material(
          color: Colors.white.withOpacity(0.10),
          child: InkWell(
            onTap: _openLocationSheet,
            borderRadius: BorderRadius.circular(22),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    weather?.icon ?? '🌤️',
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(width: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 145),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _location?.name ??
                              (_loading ? 'Weather' : 'Set Location'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.uiTitle(11.5),
                        ),
                        Text(
                          weather == null
                              ? 'Tap to choose'
                              : '${weather.temperature.round()}°C · ${weather.condition}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.uiBody(10.5, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.expand_more_rounded,
                      size: 17, color: Colors.white70),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WeatherLocationSheet extends StatefulWidget {
  final WeatherService weatherService;
  final Future<void> Function(CityLocation location) onLocationSelected;
  final String? currentError;

  const _WeatherLocationSheet({
    required this.weatherService,
    required this.onLocationSelected,
    required this.currentError,
  });

  @override
  State<_WeatherLocationSheet> createState() => _WeatherLocationSheetState();
}

class _WeatherLocationSheetState extends State<_WeatherLocationSheet> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchTimer;
  int _searchGeneration = 0;
  List<CityLocation> _results = [];
  bool _searching = false;
  bool _gettingLocation = false;
  String? _searchError;

  void _search(String query) {
    _searchTimer?.cancel();
    final generation = ++_searchGeneration;
    if (query.trim().length < 2) {
      setState(() {
        _results = [];
        _searchError = null;
        _searching = false;
      });
      return;
    }
    _searchTimer = Timer(const Duration(milliseconds: 350), () async {
      setState(() {
        _searching = true;
        _searchError = null;
        _results = [];
      });
      try {
        final results = await widget.weatherService.searchCities(query.trim());
        if (mounted && generation == _searchGeneration) {
          setState(() => _results = results);
        }
      } catch (error) {
        if (mounted && generation == _searchGeneration) {
          setState(() => _searchError = 'City search failed: $error');
        }
      } finally {
        if (mounted && generation == _searchGeneration) {
          setState(() => _searching = false);
        }
      }
    });
  }

  Future<void> _useCurrentLocation() async {
    setState(() {
      _gettingLocation = true;
      _searchError = null;
    });
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw Exception('Location services are turned off. Enable GPS and retry.');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        throw Exception('Location permission was denied.');
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception(
            'Location permission is blocked. Enable it in Android app settings.');
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 15),
        ),
      );
      await _choose(CityLocation(
        name: 'Current location',
        country: '',
        latitude: position.latitude,
        longitude: position.longitude,
      ));
    } catch (error) {
      if (mounted) setState(() => _searchError = error.toString());
    } finally {
      if (mounted) setState(() => _gettingLocation = false);
    }
  }

  Future<void> _choose(CityLocation location) async {
    setState(() {
      _searchError = null;
      _searching = true;
    });
    try {
      await widget.onLocationSelected(location);
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) setState(() => _searchError = 'Could not load weather: $error');
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Live Weather', style: AppTheme.uiTitle(19)),
          const SizedBox(height: 5),
          Text(
            'Choose a city or use your device location.',
            style: AppTheme.uiBody(13, color: Colors.white60),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _gettingLocation || _searching ? null : _useCurrentLocation,
            icon: _gettingLocation
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location_rounded),
            label: const Text('Use Current Location (GPS)'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            onChanged: _search,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search for a city worldwide',
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              fillColor: Colors.white.withOpacity(0.06),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          if (widget.currentError != null) ...[
            const SizedBox(height: 8),
            Text(
              'Latest weather update failed. Select a location to retry.',
              style: AppTheme.uiBody(12, color: Colors.orangeAccent),
            ),
          ],
          if (_searching) ...[
            const SizedBox(height: 12),
            const Center(child: CircularProgressIndicator()),
          ],
          if (_searchError != null) ...[
            const SizedBox(height: 8),
            Text(
              _searchError!,
              style: AppTheme.uiBody(12, color: Colors.orangeAccent),
            ),
          ],
          if (_results.isNotEmpty)
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _results.length,
                itemBuilder: (context, index) {
                  final city = _results[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.location_city_rounded,
                        color: Color(0xFFFFB74D)),
                    title: Text(city.name),
                    subtitle: Text(city.country),
                    onTap: _searching ? null : () => _choose(city),
                  );
                },
              ),
            ),
          if (_searchController.text.trim().length >= 2 &&
              !_searching &&
              _results.isEmpty &&
              _searchError == null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                'No matching cities found.',
                style: AppTheme.uiBody(13, color: Colors.white60),
              ),
            ),
        ],
      ),
    );
  }
}
