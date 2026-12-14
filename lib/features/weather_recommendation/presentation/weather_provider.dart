import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

class WeatherInfo {
  final double temperatureC;
  final String condition; // e.g., 'Hujan Ringan', 'Cerah'
  final bool isRainy;
  final String locationName;

  const WeatherInfo({
    required this.temperatureC,
    required this.condition,
    required this.isRainy,
    required this.locationName,
  });
}

class WeatherNotifier extends Notifier<WeatherInfo> {
  @override
  WeatherInfo build() {
    // Default mock weather (Hujan Ringan) agar smart logic langsung terlihat
    return const WeatherInfo(
      temperatureC: 24.0,
      condition: 'Hujan Ringan',
      isRainy: true,
      locationName: 'Malang (GPS Simulasi)',
    );
  }

  Future<void> refreshFromGps() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 4),
        ),
      );
      // Simulasi respons API Cuaca berdasarkan koordinat GPS
      state = WeatherInfo(
        temperatureC: 23.5,
        condition: 'Hujan Lebat',
        isRainy: true,
        locationName:
            '${pos.latitude.toStringAsFixed(2)}, ${pos.longitude.toStringAsFixed(2)}',
      );
    } catch (_) {
      // Fallback jika GPS tidak tersedia di emulator/desktop
      toggleSimulatedWeather();
    }
  }

  void toggleSimulatedWeather() {
    if (state.isRainy) {
      state = const WeatherInfo(
        temperatureC: 29.0,
        condition: 'Cerah Berawan',
        isRainy: false,
        locationName: 'Malang',
      );
    } else {
      state = const WeatherInfo(
        temperatureC: 24.0,
        condition: 'Hujan Ringan',
        isRainy: true,
        locationName: 'Malang',
      );
    }
  }
}

final weatherProvider = NotifierProvider<WeatherNotifier, WeatherInfo>(
  WeatherNotifier.new,
);
