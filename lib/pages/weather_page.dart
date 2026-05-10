import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:strawweather/services/weather_service.dart';

import '../models/weather_model.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({
    super.key,
    required this.themeMode,
    required this.onThemeToggle,
  });

  final ThemeMode themeMode;
  final VoidCallback onThemeToggle;

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  // API key
  final String apiKey = dotenv.env['apiKey'] ?? '';

  late final WeatherService _weatherService = WeatherService(apiKey);

  Weather? _weather;

  bool _isCelsius = true;

  late final TextEditingController _cityController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  // Fetch weather
  Future<void> _fetchWeather([String? cityName]) async {
    try {
      String city = cityName ?? await _weatherService.getCurrentCity();

      final weather = await _weatherService.getWeather(city);

      setState(() {
        _weather = weather;
      });
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  // Toggle °C / °F
  void _toggleTemperatureUnit() {
    setState(() {
      _isCelsius = !_isCelsius;
    });
  }

  // Night detection
  bool get isNightTime {
    final hour = DateTime.now().hour;
    return hour >= 18 || hour < 6;
  }

  // Temperature text
  String getTemperatureText() {
    if (_weather == null) return '--';

    final temp = _isCelsius
        ? _weather!.temperature
        : (_weather!.temperature * 9 / 5) + 32;

    return '${temp.round()}°${_isCelsius ? 'C' : 'F'}';
  }

  // Weather label
  String getWeatherConditionLabel() {
    if (_weather == null) return '';

    switch (_weather!.mainCondition) {
      case 'Clear':
        return 'Sunny';

      case 'Clouds':
        return 'Cloudy';

      case 'Rain':
        return 'Rainy';

      case 'Thunderstorm':
        return 'Thunderstorm';

      case 'Snow':
        return 'Snowy';

      case 'Haze':
      case 'Fog':
      case 'Mist':
      case 'Smoke':
      case 'Sand':
      case 'Ash':
      case 'Dust':
        return 'Hazy';

      case 'Drizzle':
      case 'Squall':
      case 'Tornado':
        return 'Stormy';

      default:
        return _weather!.mainCondition;
    }
  }

  // Combined display text
  String getWeatherDisplayText() {
    if (_weather == null) return '--';

    final condition = getWeatherConditionLabel();

    return '$condition, ${getTemperatureText()}';
  }

  // Weather animations
  String getWeatherAnimation(String mainCondition) {
    final night = isNightTime;

    switch (mainCondition) {
      case 'Clear':
        return night
            ? 'assets/Weather-night_clear.json'
            : 'assets/Weather-sunny.json';

      case 'Clouds':
        return night
            ? 'assets/Weather-cloudy(night).json'
            : 'assets/Weather-cloudy(day).json';

      case 'Rain':
      case 'Thunderstorm':
        return night
            ? 'assets/Weather-rainy(night).json'
            : 'assets/Weather-storm.json';

      case 'Snow':
        return 'assets/Weather-snow.json';

      case 'Haze':
      case 'Fog':
      case 'Mist':
      case 'Smoke':
      case 'Sand':
      case 'Ash':
      case 'Dust':
        return 'assets/Weather-hazy_dust_fog.json';

      case 'Drizzle':
      case 'Squall':
      case 'Tornado':
        return night
            ? 'assets/Weather-rainy(night).json'
            : 'assets/Weather-storm.json';

      default:
        return night
            ? 'assets/Weather-night_clear.json'
            : 'assets/Weather-sunny.json';
    }
  }

  // Search dialog
  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;

        final lineColor = isDark ? Colors.white : Colors.black87;

        return AlertDialog(
          title: const Text('Search City'),

          content: TextField(
            controller: _cityController,
            cursorColor: lineColor,
            style: TextStyle(color: lineColor),

            decoration: InputDecoration(
              hintText: 'Enter city name',

              hintStyle: TextStyle(color: lineColor.withOpacity(0.6)),

              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: lineColor),
              ),

              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: lineColor.withOpacity(0.6)),
              ),
            ),

            autofocus: true,

            onSubmitted: (value) {
              Navigator.of(context).pop();

              _fetchWeather(value.trim());
            },
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),

            TextButton(
              onPressed: () {
                Navigator.of(context).pop();

                _fetchWeather(_cityController.text.trim());
              },
              child: const Text('Search'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,

      appBar: AppBar(
        leading: IconButton(
          iconSize: 34,
          icon: const Icon(Icons.search),
          tooltip: 'Search city',
          onPressed: _showSearchDialog,
        ),

        actions: [
          IconButton(
            iconSize: 34,
            icon: const Icon(Icons.thermostat_rounded),
            tooltip: 'Toggle °C/°F',
            onPressed: _toggleTemperatureUnit,
          ),

          IconButton(
            iconSize: 34,

            icon: Icon(
              widget.themeMode == ThemeMode.dark
                  ? Icons.wb_sunny
                  : Icons.nightlight_round,
            ),

            tooltip: 'Toggle dark mode',

            onPressed: widget.onThemeToggle,
          ),
        ],
      ),

      body: Column(
        children: [
          const SizedBox(height: 16),

          Text(
            _weather?.cityName ?? 'Loading...',

            style: GoogleFonts.poppins(
              fontSize: 40,
              fontWeight: FontWeight.bold,
            ),
          ),

          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  SizedBox(
                    height: 260,
                    width: 260,

                    child: Lottie.asset(
                      getWeatherAnimation(_weather?.mainCondition ?? ''),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    getWeatherDisplayText(),

                    style: GoogleFonts.poppins(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
