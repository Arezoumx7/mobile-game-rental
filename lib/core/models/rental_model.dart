enum RentalStatus {
  pending,
  active,
  returned,
  overdue,
  cancelled;

  static RentalStatus fromString(String? value) {
    return RentalStatus.values.firstWhere(
      (status) => status.name == value?.toLowerCase(),
      orElse: () => RentalStatus.pending,
    );
  }
}

class RentalModel {
  final String id;
  final String userId;
  final String ownerId;
  final String boardGameId;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime? returnedDate;
  final double rentalPriceTotal;
  final double depositAmount;
  final double shippingFee;
  final double totalPaid;
  final RentalStatus status;
  final String? notes;

  const RentalModel({
    required this.id,
    required this.userId,
    required this.ownerId,
    required this.boardGameId,
    required this.startDate,
    required this.endDate,
    this.returnedDate,
    required this.rentalPriceTotal,
    required this.depositAmount,
    this.shippingFee = 0.0,
    required this.totalPaid,
    this.status = RentalStatus.pending,
    this.notes,
  });

  int get durationDays {
    final diff = endDate.difference(startDate).inDays;
    return diff <= 0 ? 1 : diff;
  }

  factory RentalModel.fromJson(Map<String, dynamic> json) {
    return RentalModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      ownerId: json['owner_id'] as String? ?? '',
      boardGameId: json['board_game_id'] as String? ?? '',
      startDate: DateTime.tryParse(json['start_date'] as String? ?? '') ??
          DateTime.now(),
      endDate:
          DateTime.tryParse(json['end_date'] as String? ?? '') ?? DateTime.now(),
      returnedDate: json['returned_date'] != null
          ? DateTime.tryParse(json['returned_date'] as String)
          : null,
      rentalPriceTotal:
          (json['rental_price_total'] as num?)?.toDouble() ?? 0.0,
      depositAmount: (json['deposit_amount'] as num?)?.toDouble() ?? 0.0,
      shippingFee: (json['shipping_fee'] as num?)?.toDouble() ?? 0.0,
      totalPaid: (json['total_paid'] as num?)?.toDouble() ?? 0.0,
      status: RentalStatus.fromString(json['status'] as String?),
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'owner_id': ownerId,
      'board_game_id': boardGameId,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'returned_date': returnedDate?.toIso8601String(),
      'rental_price_total': rentalPriceTotal,
      'deposit_amount': depositAmount,
      'shipping_fee': shippingFee,
      'total_paid': totalPaid,
      'status': status.name,
      'notes': notes,
    };
  }

  RentalModel copyWith({
    String? id,
    String? userId,
    String? ownerId,
    String? boardGameId,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? returnedDate,
    double? rentalPriceTotal,
    double? depositAmount,
    double? shippingFee,
    double? totalPaid,
    RentalStatus? status,
    String? notes,
  }) {
    return RentalModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      ownerId: ownerId ?? this.ownerId,
      boardGameId: boardGameId ?? this.boardGameId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      returnedDate: returnedDate ?? this.returnedDate,
      rentalPriceTotal: rentalPriceTotal ?? this.rentalPriceTotal,
      depositAmount: depositAmount ?? this.depositAmount,
      shippingFee: shippingFee ?? this.shippingFee,
      totalPaid: totalPaid ?? this.totalPaid,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }
}
