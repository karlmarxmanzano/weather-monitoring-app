import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import '../models/current_weather.dart';

class RtdbService {
  RtdbService({FirebaseDatabase? database})
    : _db = database ?? FirebaseDatabase.instance;

  final FirebaseDatabase _db;

  DatabaseReference get _currentRef => _db.ref('weather_station/current');

  Stream<CurrentWeather?> streamCurrentWeather() {
    return _currentRef.onValue.map((event) {
      final data = event.snapshot.value;
      if (data == null) return null;

      if (data is Map<dynamic, dynamic>) {
        return CurrentWeather.fromMap(Map<String, dynamic>.from(data));
      }

      return null;
    });
  }

  Future<void> setCurrent(CurrentWeather weather) async {
    await _currentRef.set(weather.toMap());
  }

  DatabaseReference get _connectionStatusRef => _db.ref('connection/status');

  Stream<String?> streamConnectionStatus() {
    return _connectionStatusRef.onValue.map((event) {
      final raw = event.snapshot.value;
      if (raw == null) return null;

      return raw.toString();
    });
  }

  DatabaseReference get _lastSeenRef => _db.ref('connection/last_seen');

  Stream<DateTime?> streamLastSeen() {
    return _lastSeenRef.onValue.map((event) {
      final raw = event.snapshot.value;
      if (raw == null) return null;

      try {
        if (raw is int) {
          return DateTime.fromMillisecondsSinceEpoch(raw);
        }

        if (raw is double) {
          return DateTime.fromMillisecondsSinceEpoch(raw.toInt());
        }

        if (raw is String) {
          final parsed = int.parse(raw);
          return DateTime.fromMillisecondsSinceEpoch(parsed);
        }
      } catch (_) {
        return null;
      }

      return null;
    });
  }
}
