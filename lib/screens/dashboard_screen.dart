import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:weather_monitoring_tool/enums/weather_type.dart';
import 'package:weather_monitoring_tool/services/notification_service.dart';
import '../models/current_weather.dart';
import '../services/rtdb_service.dart';
import '../services/home_widget_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _service = RtdbService();

  // Subscriptions
  StreamSubscription<CurrentWeather?>? _weatherSub;
  StreamSubscription<String?>? _connSub;
  StreamSubscription<DateTime?>? _lastSeenSub;

  // Data
  CurrentWeather? _currentWeather;
  String? _connectionStatus; // "online" / "offline" / null
  DateTime? _lastSeen;

  // Notification
  int? _lastUpdateId;

  @override
  void initState() {
    super.initState();

    // Listen to Firebase Realtime Database for current weather
    _weatherSub = _service.streamCurrentWeather().listen((weather) async {
      if (weather == null) return;
      setState(() {
        _currentWeather = weather;
      });

      final isNewUpdate =
          (_lastUpdateId == null) || (_lastUpdateId != weather.updatedAt);
      setState(() {
        _currentWeather = weather;
        if (isNewUpdate) _lastUpdateId = weather.updatedAt;
      });

      // Update Home Screen widget (if you use one)
      await HomeWidgetService.saveAndUpdate(
        temp: weather.temperature,
        humidity: weather.humidity,
        pressure: weather.pressure,
        windSpeed: weather.windSpeed,
        rainfall: weather.rainfall,
        updatedAt: weather.updatedAt,
      );

      if (isNewUpdate) {
        final temp = weather.temperature.toStringAsFixed(1);
        final hum = weather.humidity.toStringAsFixed(0);
        final rain = weather.rainfall.toStringAsFixed(1);
        final wind = weather.windSpeed.toStringAsFixed(1);

        await NotificationService().show(
          title: 'Weather updated',
          body:
              'Temp: $temp°C • Humidity: $hum% • Wind: $wind m/s • Rain: $rain mm',
          payload: 'weather_update_${weather.updatedAt}',
        );
      }
    });

    // NEW: Listen to connection status
    _connSub = _service.streamConnectionStatus().listen((status) async {
      setState(() {
        _connectionStatus = status; // "online" / "offline" / unknown
      });
    });

    // NEW: Listen to last seen timestamp
    _lastSeenSub = _service.streamLastSeen().listen((dt) async {
      setState(() {
        _lastSeen = dt;
      });
    });
  }

  @override
  void dispose() {
    _weatherSub?.cancel();
    _connSub?.cancel();
    _lastSeenSub?.cancel();
    super.dispose();
  }

  // WeatherType _mapWeather(CurrentWeather weather) {
  //   // Map your weather condition to the enum
  //   if (weather.rainfall > 10) return WeatherType.heavyRain;
  //   if (weather.rainfall > 2) return WeatherType.moderateRain;
  //   if (weather.rainfall > 0) return WeatherType.lightRain;
  //   if (weather.temperature > 25) return WeatherType.sunny;
  //   return WeatherType.cloudy;
  // }

  // Helper: format "time ago" for last seen
  String _formatTimeAgo(DateTime? time) {
    if (time == null) return '—';
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';

    // Fallback to date if older
    final y = time.year.toString().padLeft(4, '0');
    final mo = time.month.toString().padLeft(2, '0');
    final d = time.day.toString().padLeft(2, '0');
    final h = time.hour.toString().padLeft(2, '0');
    final mi = time.minute.toString().padLeft(2, '0');
    return '$y-$mo-$d $h:$mi';
  }

  // Helper: map status -> color
  Color _statusColor(String? status) {
    if (status == null) return Colors.grey.shade400;
    switch (status.toLowerCase()) {
      case 'online':
        return Colors.greenAccent.shade400;
      case 'offline':
        return Colors.redAccent.shade200;
      default:
        return Colors.orangeAccent.shade200;
    }
  }

  @override
  Widget build(BuildContext context) {
    // If weather not yet loaded, keep your loading behavior
    if (_currentWeather == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final weatherTheme = _getWeatherTheme(_currentWeather!.type);

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: weatherTheme.gradient,
          ),
        ),

        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // _ConnectionStatusBar(
                //   status: _connectionStatus,
                //   lastSeen: _lastSeen,
                //   statusColor: _statusColor(_connectionStatus),
                //   formatTimeAgo: _formatTimeAgo,
                // ),
                const SizedBox(height: 40),

                Icon(weatherTheme.icon, size: 120, color: Colors.white),
                const SizedBox(height: 20),

                RichText(
                  text: TextSpan(
                    style: GoogleFonts.poppins(
                      fontSize: 72,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    children: [
                      TextSpan(
                        text: _currentWeather!.temperature.toStringAsFixed(1),
                      ),
                      WidgetSpan(
                        child: Transform.translate(
                          offset: const Offset(2, -50),
                          child: Text(
                            "°C",
                            style: GoogleFonts.poppins(
                              fontSize: 42,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Metrics row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    WeatherInfo(
                      icon: const Icon(Icons.air, color: Colors.white),
                      value:
                          "${_currentWeather!.windSpeed.toStringAsFixed(1)} m/s",
                      label: "Wind",
                    ),
                    WeatherInfo(
                      icon: Transform.rotate(
                        angle:
                            _currentWeather!.windDirectionValue * math.pi / 180,
                        child: const Icon(
                          Icons.navigation,
                          color: Colors.white,
                        ),
                      ),
                      value: _currentWeather!.windDirection
                          .toString(), // Could rotate based on windDegrees later
                      label: "Wind Direction",
                    ),
                    WeatherInfo(
                      icon: const Icon(Icons.water_drop, color: Colors.white),
                      value: "${_currentWeather!.humidity.toStringAsFixed(0)}%",
                      label: "Humidity",
                    ),
                    WeatherInfo(
                      icon: const Icon(Icons.speed, color: Colors.white),
                      value:
                          "${_currentWeather!.pressure.toStringAsFixed(1)} hPa",
                      label: "Pressure",
                    ),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WeatherInfo extends StatelessWidget {
  final Widget icon;
  final String value;
  final String label;

  const WeatherInfo({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        icon,
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }
}

class WeatherTheme {
  final List<Color> gradient;
  final IconData icon;

  WeatherTheme({required this.gradient, required this.icon});
}

WeatherTheme _getWeatherTheme(String type) {
  switch (type) {
    case 'sunny':
      return WeatherTheme(
        gradient: [const Color(0xFFF9D423), const Color(0xFFFF4E50)],
        icon: Icons.wb_sunny,
      );
    case 'lightRain':
      return WeatherTheme(
        gradient: [const Color(0xFF4A90E2), const Color(0xFF1C3D5A)],
        icon: Icons.grain,
      );
    case 'moderateRain':
      return WeatherTheme(
        gradient: [const Color(0xFF357ABD), const Color(0xFF0D274D)],
        icon: Icons.umbrella,
      );
    case 'heavyRain':
      return WeatherTheme(
        gradient: [const Color(0xFF1B3A6B), const Color(0xFF0A1C3F)],
        icon: Icons.beach_access,
      );
    case 'cloudy':
      return WeatherTheme(
        gradient: [const Color(0xFF757F9A), const Color(0xFFD7DDE8)],
        icon: Icons.wb_cloudy,
      );
    case 'night':
      return WeatherTheme(
        gradient: [
          const Color(0xFF0F2027),
          const Color(0xFF203A43),
          const Color(0xFF2C5364),
        ],
        icon: Icons.nightlight_round,
      );
    default:
      return WeatherTheme(
        gradient: [const Color(0xFF757F9A), const Color(0xFFD7DDE8)],
        icon: Icons.wb_cloudy,
      );
  }
}

class _ConnectionStatusBar extends StatelessWidget {
  final String? status;
  final DateTime? lastSeen;
  final Color statusColor;
  final String Function(DateTime?) formatTimeAgo;

  const _ConnectionStatusBar({
    required this.status,
    required this.lastSeen,
    required this.statusColor,
    required this.formatTimeAgo,
  });

  @override
  Widget build(BuildContext context) {
    final textStyleTitle = GoogleFonts.poppins(
      color: Colors.white,
      fontWeight: FontWeight.w600,
      fontSize: 14,
    );
    final textStyleValue = GoogleFonts.poppins(
      color: Colors.white,
      fontWeight: FontWeight.w500,
      fontSize: 13,
    );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          // status dot
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: statusColor.withOpacity(0.6),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          // status text
          Expanded(
            child: Row(
              children: [
                Text('Status: ', style: textStyleTitle),
                Text(
                  (status ?? 'unknown').toUpperCase(),
                  style: textStyleValue,
                ),
              ],
            ),
          ),

          // last seen
          Row(
            children: [
              const Icon(Icons.schedule, size: 16, color: Colors.white),
              const SizedBox(width: 6),
              Text('Last: ', style: textStyleTitle),
              Text(formatTimeAgo(lastSeen), style: textStyleValue),
            ],
          ),
        ],
      ),
    );
  }
}
