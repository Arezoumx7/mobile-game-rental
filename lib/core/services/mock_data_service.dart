import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/board_game_model.dart';
import '../models/penalty_model.dart';
import '../models/rental_model.dart';
import '../models/user_model.dart';

class MockDataService {
  static final List<UserModel> users = [
    const UserModel(
      id: 'admin-1',
      name: 'Admin Sistem',
      email: 'admin@boardgamerental.id',
      role: UserRole.admin,
      phone: '081111111111',
    ),
    const UserModel(
      id: 'owner-1',
      name: 'Budi Santoso',
      email: 'budi@meeplehouse.id',
      role: UserRole.owner,
      phone: '081234567890',
      address: 'Jl. Soekarno Hatta No. 45, Malang',
      latitude: -7.9467,
      longitude: 112.6157,
      storeName: 'Meeple House Malang',
    ),
    const UserModel(
      id: 'owner-2',
      name: 'Siti Rahma',
      email: 'siti@dicecafe.id',
      role: UserRole.owner,
      phone: '081298765432',
      address: 'Jl. Ijen No. 12, Malang',
      latitude: -7.9771,
      longitude: 112.6245,
      storeName: 'Dice & Brew Cafe',
    ),
    const UserModel(
      id: 'user-1',
      name: 'Andi Wijaya',
      email: 'andi@student.ub.ac.id',
      role: UserRole.user,
      phone: '085612345678',
      address: 'Jl. Veteran No. 10, Malang',
      latitude: -7.9553,
      longitude: 112.6145,
    ),
  ];

  static final List<BoardGameModel> boardGames = [
    BoardGameModel(
      id: 'game-1',
      ownerId: 'owner-1',
      title: 'Catan',
      description:
          'Permainan strategi klasik membangun pemukiman, jalan, dan berdagang sumber daya.',
      category: 'Strategy',
      minPlayers: 3,
      maxPlayers: 4,
      durationMinutes: 90,
      pricePerDay: 35000,
      depositAmount: 100000,
      purchasePrice: 750000,
      isIndoorRecommended: true,
      isAvailable: true,
      blockedDates: [
        DateTime(2026, 12, 25),
        DateTime(2026, 12, 31),
      ],
    ),
    BoardGameModel(
      id: 'game-2',
      ownerId: 'owner-1',
      title: 'Exploding Kittens',
      description:
          'Permainan kartu cepat penuh tawa dan strategi ringan untuk dimainkan bersama teman.',
      category: 'Party',
      minPlayers: 2,
      maxPlayers: 5,
      durationMinutes: 20,
      pricePerDay: 20000,
      depositAmount: 50000,
      purchasePrice: 350000,
      isIndoorRecommended: true,
      isAvailable: true,
    ),
    BoardGameModel(
      id: 'game-3',
      ownerId: 'owner-2',
      title: 'Ticket to Ride',
      description:
          'Bangun rute kereta api melintasi kota-kota besar dan selesaikan misi perjalanan.',
      category: 'Family',
      minPlayers: 2,
      maxPlayers: 5,
      durationMinutes: 60,
      pricePerDay: 40000,
      depositAmount: 120000,
      purchasePrice: 850000,
      isIndoorRecommended: true,
      isAvailable: true,
    ),
  ];

  static final List<RentalModel> rentals = [
    RentalModel(
      id: 'rent-1',
      userId: 'user-1',
      ownerId: 'owner-1',
      boardGameId: 'game-1',
      startDate: DateTime(2026, 12, 10),
      endDate: DateTime(2026, 12, 12),
      rentalPriceTotal: 70000,
      depositAmount: 100000,
      shippingFee: 10000,
      totalPaid: 180000,
      status: RentalStatus.overdue,
      notes: 'Pengiriman via kurir lokal',
    ),
  ];

  static final List<PenaltyModel> penalties = [
    PenaltyModel(
      id: 'pen-1',
      rentalId: 'rent-1',
      ownerId: 'owner-1',
      userId: 'user-1',
      type: PenaltyType.lateReturn,
      lateDays: 2,
      lateFeePerDay: 15000,
      damageFee: 0,
      totalPenalty: 30000,
      description: 'Terlambat mengembalikan 2 hari',
      isPaid: false,
      createdAt: DateTime(2026, 12, 14),
    ),
  ];
}

final mockUsersProvider = Provider<List<UserModel>>((ref) {
  return MockDataService.users;
});

final mockBoardGamesProvider = Provider<List<BoardGameModel>>((ref) {
  return MockDataService.boardGames;
});

final mockRentalsProvider = Provider<List<RentalModel>>((ref) {
  return MockDataService.rentals;
});

final mockPenaltiesProvider = Provider<List<PenaltyModel>>((ref) {
  return MockDataService.penalties;
});
