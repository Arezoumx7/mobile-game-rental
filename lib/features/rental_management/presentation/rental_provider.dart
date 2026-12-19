import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/rental_model.dart';
import '../../../core/services/mock_data_service.dart';

class LateFeeNotifier extends Notifier<double> {
  @override
  double build() => 15000;

  void setLateFee(double value) {
    state = value < 0 ? 0 : value;
  }
}

final lateFeePerDayProvider = NotifierProvider<LateFeeNotifier, double>(
  LateFeeNotifier.new,
);

class RentalNotifier extends Notifier<List<RentalModel>> {

  @override
  List<RentalModel> build() {
    return [
      ...ref.read(mockRentalsProvider),
      RentalModel(
        id: 'rent-2',
        userId: 'user-1',
        ownerId: 'owner-1',
        boardGameId: 'game-2',
        startDate: DateTime(2026, 12, 15),
        endDate: DateTime(2026, 12, 17),
        rentalPriceTotal: 40000,
        depositAmount: 50000,
        shippingFee: 0,
        totalPaid: 90000,
        status: RentalStatus.pending,
        notes: 'Self-Pickup di toko',
      ),
    ];
  }

  void approveRental(String id) {
    state = [
      for (final r in state)
        if (r.id == id) r.copyWith(status: RentalStatus.active) else r,
    ];
  }

  void rejectRental(String id) {
    state = [
      for (final r in state)
        if (r.id == id) r.copyWith(status: RentalStatus.cancelled) else r,
    ];
  }

  void markReturned(String id) {
    state = [
      for (final r in state)
        if (r.id == id)
          r.copyWith(
            status: RentalStatus.returned,
            returnedDate: DateTime.now(),
          )
        else
          r,
    ];
  }

  int calculateLateDays(RentalModel rental) {
    if (rental.status == RentalStatus.returned ||
        rental.status == RentalStatus.cancelled) {
      return 0;
    }
    final now = DateTime.now();
    final diff = now.difference(rental.endDate).inDays;
    return diff > 0 ? diff : 0;
  }

  double calculateLatePenalty(RentalModel rental) {
    final feePerDay = ref.read(lateFeePerDayProvider);
    return calculateLateDays(rental) * feePerDay;
  }
}

final rentalProvider = NotifierProvider<RentalNotifier, List<RentalModel>>(
  RentalNotifier.new,
);
