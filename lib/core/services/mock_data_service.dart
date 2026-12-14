import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/board_game_model.dart';
import '../models/penalty_model.dart';
import '../models/rental_model.dart';
import '../models/user_model.dart';

class MockDataService {
  static final List<UserModel> users = [
    const UserModel(
      id: 'admin-1',
      name: 'Admin Developer',
      email: 'admin@meeplego.id',
      role: UserRole.admin,
      phone: '081111111111',
      address: 'Kantor Pusat MeepleGo, Malang',
    ),
    const UserModel(
      id: 'owner-1',
      name: 'Budi Santoso',
      email: 'owner@meeplego.id',
      role: UserRole.owner,
      phone: '081234567890',
      address: 'Jl. Soekarno Hatta No. 45, Malang',
      latitude: -7.9467,
      longitude: 112.6157,
      storeName: 'MeepleGo Store',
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
    const UserModel(
      id: 'user-2',
      name: 'Rina Kusuma',
      email: 'rina@meeplego.id',
      role: UserRole.user,
      phone: '085798765432',
      address: 'Jl. Ijen No. 12, Malang',
      latitude: -7.9771,
      longitude: 112.6245,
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
      stock: 4,
      imageUrl:
          'https://cf.geekdo-images.com/W3Bsga_uLP9kO91gZ7H8yw__itemrep/img/IzYEUm_gWFuRFOL8gDUPO4g1Y2Y=/fit-in/246x300/filters:strip_icc()/pic2419375.jpg',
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
      stock: 6,
      imageUrl:
          'https://cf.geekdo-images.com/N8bL53-pRU7KLZfNmCXaUg__itemrep/img/2lQ1cK8C3W4wJ5r9Y3n9bQ==/fit-in/246x300/filters:strip_icc()/pic2691976.png',
    ),
    BoardGameModel(
      id: 'game-3',
      ownerId: 'owner-1',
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
      stock: 3,
      imageUrl:
          'https://cf.geekdo-images.com/ZWJg0dCdrWHxVnc0eFXK8w__itemrep/img/iiTIuTkcC3b9T5e4s6N7rX8=/fit-in/246x300/filters:strip_icc()/pic38668.jpg',
    ),
    BoardGameModel(
      id: 'game-4',
      ownerId: 'owner-1',
      title: 'UNO Flip!',
      description:
          'Permainan kartu dua sisi dengan aksi seru untuk nongkrong bareng.',
      category: 'Party',
      minPlayers: 2,
      maxPlayers: 10,
      durationMinutes: 30,
      pricePerDay: 15000,
      depositAmount: 40000,
      purchasePrice: 200000,
      isIndoorRecommended: true,
      isAvailable: true,
      stock: 8,
      imageUrl:
          'https://cf.geekdo-images.com/71tX7iJ3J3N3M6n4t2o2qA__itemrep/img/p9a9K3bQ8x9R3T2s1X5w=/fit-in/246x300/filters:strip_icc()/pic4561731.jpg',
    ),
    BoardGameModel(
      id: 'game-5',
      ownerId: 'owner-1',
      title: 'Azul',
      description:
          'Susun ubin mozaik warna-warni istana Portugal dengan strategi elegan.',
      category: 'Strategy',
      minPlayers: 2,
      maxPlayers: 4,
      durationMinutes: 45,
      pricePerDay: 35000,
      depositAmount: 100000,
      purchasePrice: 680000,
      isIndoorRecommended: true,
      isAvailable: true,
      stock: 2,
      imageUrl:
          'https://cf.geekdo-images.com/aPSHJO0d0XOpQR5X-wJonw__itemrep/img/6397331.jpg',
    ),
    BoardGameModel(
      id: 'game-6',
      ownerId: 'owner-1',
      title: 'Pandemic',
      description:
          'Game kooperatif menyelamatkan dunia dari wabah penyakit bersama tim.',
      category: 'Co-op',
      minPlayers: 2,
      maxPlayers: 4,
      durationMinutes: 45,
      pricePerDay: 38000,
      depositAmount: 100000,
      purchasePrice: 720000,
      isIndoorRecommended: true,
      isAvailable: false,
      stock: 0,
      imageUrl:
          'https://cf.geekdo-images.com/S3ybV1LAp-8SnHIXLLjVqA__itemrep/img/w5679199.jpg',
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
    RentalModel(
      id: 'rent-2',
      userId: 'user-2',
      ownerId: 'owner-1',
      boardGameId: 'game-2',
      startDate: DateTime(2026, 12, 14),
      endDate: DateTime(2026, 12, 17),
      rentalPriceTotal: 60000,
      depositAmount: 50000,
      shippingFee: 0,
      totalPaid: 110000,
      status: RentalStatus.active,
      notes: 'Self-Pickup di toko MeepleGo',
    ),
    RentalModel(
      id: 'rent-3',
      userId: 'user-1',
      ownerId: 'owner-1',
      boardGameId: 'game-3',
      startDate: DateTime(2026, 12, 1),
      endDate: DateTime(2026, 12, 3),
      returnedDate: DateTime(2026, 12, 3),
      rentalPriceTotal: 80000,
      depositAmount: 120000,
      shippingFee: 0,
      totalPaid: 200000,
      status: RentalStatus.returned,
      notes: 'Dikembalikan tepat waktu & lengkap',
    ),
  ];

  static final List<PenaltyModel> penalties = [
    PenaltyModel(
      id: 'pen-1',
      rentalId: 'rent-1',
      ownerId: 'owner-1',
      userId: 'user-1',
      type: PenaltyType.lateReturn,
      lateDays: 3,
      lateFeePerDay: 15000,
      damageFee: 0,
      totalPenalty: 45000,
      description: 'Terlambat mengembalikan 3 hari',
      isPaid: false,
      createdAt: DateTime(2026, 12, 15),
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
