import 'package:weather_monitoring_tool/enums/weather_type.dart';

class CurrentWeather {
  final double temperature;
  final double humidity;
  final double pressure;
  final double windSpeed;
  final String windDirection;
  final int windDirectionValue;
  final double rainfall;
  final int updatedAt;
  final String type;

  const CurrentWeather({
    required this.temperature,
    required this.humidity,
    required this.pressure,
    required this.windSpeed,
    required this.windDirection,
    required this.windDirectionValue,
    required this.rainfall,
    required this.updatedAt,
    required this.type,
  });

  factory CurrentWeather.fromMap(Map<dynamic, dynamic> map) {
    double toDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    int toInt(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString()) ?? 0;
    }

    return CurrentWeather(
      temperature: toDouble(map['temperature']),
      humidity: toDouble(map['humidity']),
      pressure: toDouble(map['pressure']),
      windSpeed: toDouble(map['wind_speed']),
      windDirection: map['wind_direction'].toString(),
      windDirectionValue: toInt(map['wind_direction_value']),
      rainfall: toDouble(map['rainfall']),
      updatedAt: toInt(map['timestamp']),
      type: map['weather'].toString(),
    );
  }

  Map<String, dynamic> toMap() => {
    'temperature': temperature,
    'humidity': humidity,
    'pressure': pressure,
    'wind_speed': windSpeed,
    'wind_direction': windDirection,
    'wind_direction_value': windDirectionValue,
    'rainfall': rainfall,
    'updatedAt': updatedAt,
    'type': type,
  };
}
