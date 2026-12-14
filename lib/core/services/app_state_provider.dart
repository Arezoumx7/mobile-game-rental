import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/rental_model.dart';
import '../models/user_model.dart';
import 'mock_data_service.dart';

class StoreConfig {
  final String storeName;
  final String address;
  final double latitude;
  final double longitude;
  final String phone;
  final String openHours;
  final bool isStoreOpen;
  final bool weatherApiEnabled;
  final bool mapApiEnabled;
  final String weatherApiEndpoint;
  final String mapTileEndpoint;
  final double lateFeePerDay;

  const StoreConfig({
    this.storeName = 'MeepleGo Store',
    this.address = 'Jl. Soekarno Hatta No. 45, Malang',
    this.latitude = -7.9467,
    this.longitude = 112.6157,
    this.phone = '081234567890',
    this.openHours = '09:00 - 21:00 WIB',
    this.isStoreOpen = true,
    this.weatherApiEnabled = true,
    this.mapApiEnabled = true,
    this.weatherApiEndpoint = 'https://api.open-meteo.com/v1/forecast',
    this.mapTileEndpoint = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    this.lateFeePerDay = 15000,
  });

  StoreConfig copyWith({
    String? storeName,
    String? address,
    double? latitude,
    double? longitude,
    String? phone,
    String? openHours,
    bool? isStoreOpen,
    bool? weatherApiEnabled,
    bool? mapApiEnabled,
    String? weatherApiEndpoint,
    String? mapTileEndpoint,
    double? lateFeePerDay,
  }) {
    return StoreConfig(
      storeName: storeName ?? this.storeName,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      phone: phone ?? this.phone,
      openHours: openHours ?? this.openHours,
      isStoreOpen: isStoreOpen ?? this.isStoreOpen,
      weatherApiEnabled: weatherApiEnabled ?? this.weatherApiEnabled,
      mapApiEnabled: mapApiEnabled ?? this.mapApiEnabled,
      weatherApiEndpoint: weatherApiEndpoint ?? this.weatherApiEndpoint,
      mapTileEndpoint: mapTileEndpoint ?? this.mapTileEndpoint,
      lateFeePerDay: lateFeePerDay ?? this.lateFeePerDay,
    );
  }
}

class StoreConfigNotifier extends Notifier<StoreConfig> {
  @override
  StoreConfig build() => const StoreConfig();

  void updateLocation(double lat, double lng) {
    state = state.copyWith(latitude: lat, longitude: lng);
  }

  void toggleStoreOpen(bool isOpen) {
    state = state.copyWith(isStoreOpen: isOpen);
  }

  void updateApiSettings({
    bool? weatherApiEnabled,
    bool? mapApiEnabled,
    String? weatherApiEndpoint,
    String? mapTileEndpoint,
    String? storeName,
    String? address,
    double? lateFeePerDay,
  }) {
    state = state.copyWith(
      weatherApiEnabled: weatherApiEnabled,
      mapApiEnabled: mapApiEnabled,
      weatherApiEndpoint: weatherApiEndpoint,
      mapTileEndpoint: mapTileEndpoint,
      storeName: storeName,
      address: address,
      lateFeePerDay: lateFeePerDay,
    );
  }
}

final storeConfigProvider = NotifierProvider<StoreConfigNotifier, StoreConfig>(
  StoreConfigNotifier.new,
);

enum LogLevel { info, api, action, warn }

class ActivityLogEntry {
  final String id;
  final DateTime timestamp;
  final LogLevel level;
  final String actor;
  final String message;

  const ActivityLogEntry({
    required this.id,
    required this.timestamp,
    required this.level,
    required this.actor,
    required this.message,
  });
}

class ActivityLogNotifier extends Notifier<List<ActivityLogEntry>> {
  @override
  List<ActivityLogEntry> build() {
    final now = DateTime.now();
    return [
      ActivityLogEntry(
        id: 'log-1',
        timestamp: now.subtract(const Duration(minutes: 12)),
        level: LogLevel.info,
        actor: 'SYSTEM',
        message: 'MeepleGo Core initialized (Single-Store Mode)',
      ),
      ActivityLogEntry(
        id: 'log-2',
        timestamp: now.subtract(const Duration(minutes: 8)),
        level: LogLevel.api,
        actor: 'MAP_API',
        message: 'OpenStreetMap TileLayer bound to (-7.9467, 112.6157)',
      ),
      ActivityLogEntry(
        id: 'log-3',
        timestamp: now.subtract(const Duration(minutes: 4)),
        level: LogLevel.api,
        actor: 'WEATHER_API',
        message: 'Open-Meteo endpoint ready for store coordinates',
      ),
    ];
  }

  void addLog(LogLevel level, String actor, String message) {
    final entry = ActivityLogEntry(
      id: 'log-${DateTime.now().microsecondsSinceEpoch}',
      timestamp: DateTime.now(),
      level: level,
      actor: actor,
      message: message,
    );
    state = [entry, ...state];
  }

  void clear() {
    state = [];
    addLog(LogLevel.warn, 'ADMIN', 'Console log dibersihkan');
  }
}

final activityLogProvider =
    NotifierProvider<ActivityLogNotifier, List<ActivityLogEntry>>(
  ActivityLogNotifier.new,
);

class UsersNotifier extends Notifier<List<UserModel>> {
  @override
  List<UserModel> build() => List<UserModel>.from(MockDataService.users);

  void addUser(UserModel user) {
    state = [...state, user];
    ref
        .read(activityLogProvider.notifier)
        .addLog(LogLevel.action, 'USER_CRUD', 'Tambah user: ${user.email} (${user.role.name})');
  }

  void updateUser(UserModel updated) {
    state = [
      for (final u in state)
        if (u.id == updated.id) updated else u,
    ];
    ref
        .read(activityLogProvider.notifier)
        .addLog(LogLevel.action, 'USER_CRUD', 'Update user: ${updated.email}');
  }

  void deleteUser(String id) {
    final target = state.where((u) => u.id == id).firstOrNull;
    state = state.where((u) => u.id != id).toList();
    ref.read(activityLogProvider.notifier).addLog(
          LogLevel.warn,
          'USER_CRUD',
          'Hapus user: ${target?.email ?? id}',
        );
  }
}

final usersProvider = NotifierProvider<UsersNotifier, List<UserModel>>(
  UsersNotifier.new,
);

class RentalsNotifier extends Notifier<List<RentalModel>> {
  @override
  List<RentalModel> build() => List<RentalModel>.from(MockDataService.rentals);

  void addRental(RentalModel rental) {
    state = [rental, ...state];
    ref.read(activityLogProvider.notifier).addLog(
          LogLevel.action,
          'RENTAL',
          'Peminjaman baru ${rental.id} dibuat oleh user ${rental.userId}',
        );
  }

  void updateStatus(String rentalId, RentalStatus status, {DateTime? returnedDate}) {
    state = [
      for (final r in state)
        if (r.id == rentalId)
          r.copyWith(
            status: status,
            returnedDate: returnedDate ?? r.returnedDate,
          )
        else
          r,
    ];
    ref.read(activityLogProvider.notifier).addLog(
          LogLevel.action,
          'RENTAL',
          'Status peminjaman $rentalId diubah menjadi ${status.name}',
        );
  }
}

final rentalsProvider = NotifierProvider<RentalsNotifier, List<RentalModel>>(
  RentalsNotifier.new,
);
