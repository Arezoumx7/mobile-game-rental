import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/app_state_provider.dart';

class WeatherInfo {
  final double temperatureC;
  final String condition;
  final bool isRainy;
  final String locationName;
  final bool isLoading;
  final bool isLiveApi;
  final DateTime updatedAt;

  const WeatherInfo({
    required this.temperatureC,
    required this.condition,
    required this.isRainy,
    required this.locationName,
    this.isLoading = false,
    this.isLiveApi = false,
    required this.updatedAt,
  });

  WeatherInfo copyWith({
    double? temperatureC,
    String? condition,
    bool? isRainy,
    String? locationName,
    bool? isLoading,
    bool? isLiveApi,
    DateTime? updatedAt,
  }) {
    return WeatherInfo(
      temperatureC: temperatureC ?? this.temperatureC,
      condition: condition ?? this.condition,
      isRainy: isRainy ?? this.isRainy,
      locationName: locationName ?? this.locationName,
      isLoading: isLoading ?? this.isLoading,
      isLiveApi: isLiveApi ?? this.isLiveApi,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class WeatherNotifier extends Notifier<WeatherInfo> {
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 5),
    ),
  );

  @override
  WeatherInfo build() {
    final store = ref.read(storeConfigProvider);
    Future.microtask(fetchStoreWeather);
    return WeatherInfo(
      temperatureC: 24.5,
      condition: 'Hujan Ringan',
      isRainy: true,
      locationName: '${store.storeName} • Malang',
      updatedAt: DateTime.now(),
    );
  }

  Future<void> fetchStoreWeather() async {
    final store = ref.read(storeConfigProvider);
    if (!store.weatherApiEnabled) {
      state = state.copyWith(
        isLoading: false,
        isLiveApi: false,
        locationName: '${store.storeName} (API Nonaktif)',
        updatedAt: DateTime.now(),
      );
      return;
    }

    state = state.copyWith(isLoading: true);
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        store.weatherApiEndpoint,
        queryParameters: {
          'latitude': store.latitude,
          'longitude': store.longitude,
          'current': 'temperature_2m,weather_code',
          'timezone': 'Asia/Jakarta',
        },
      );

      final current = response.data?['current'] as Map<String, dynamic>?;
      final temp = (current?['temperature_2m'] as num?)?.toDouble() ?? 26.0;
      final code = (current?['weather_code'] as num?)?.toInt() ?? 0;
      final parsed = _mapWeatherCode(code);

      state = WeatherInfo(
        temperatureC: temp,
        condition: parsed.$1,
        isRainy: parsed.$2,
        locationName: store.storeName,
        isLoading: false,
        isLiveApi: true,
        updatedAt: DateTime.now(),
      );

      ref.read(activityLogProvider.notifier).addLog(
            LogLevel.api,
            'WEATHER_API',
            'Cuaca toko diperbarui: ${temp.toStringAsFixed(1)}°C (${parsed.$1})',
          );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        isLiveApi: false,
        locationName: '${store.storeName} (Offline Fallback)',
        updatedAt: DateTime.now(),
      );
      ref.read(activityLogProvider.notifier).addLog(
            LogLevel.warn,
            'WEATHER_API',
            'Gagal memanggil Open-Meteo, menggunakan data cuaca fallback toko',
          );
    }
  }

  void toggleSimulatedWeather() {
    final store = ref.read(storeConfigProvider);
    if (state.isRainy) {
      state = WeatherInfo(
        temperatureC: 29.0,
        condition: 'Cerah Berawan',
        isRainy: false,
        locationName: store.storeName,
        isLiveApi: false,
        updatedAt: DateTime.now(),
      );
    } else {
      state = WeatherInfo(
        temperatureC: 24.0,
        condition: 'Hujan Ringan',
        isRainy: true,
        locationName: store.storeName,
        isLiveApi: false,
        updatedAt: DateTime.now(),
      );
    }
  }

  (String, bool) _mapWeatherCode(int code) {
    if (code == 0) return ('Cerah', false);
    if (code <= 3) return ('Berawan', false);
    if (code <= 48) return ('Berkabut', false);
    if (code <= 67) return ('Hujan Ringan', true);
    if (code <= 82) return ('Hujan Lebat', true);
    return ('Badai Petir', true);
  }
}

final weatherProvider = NotifierProvider<WeatherNotifier, WeatherInfo>(
  WeatherNotifier.new,
);
