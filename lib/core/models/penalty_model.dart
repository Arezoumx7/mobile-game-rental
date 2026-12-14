enum PenaltyType {
  lateReturn,
  minorDamage,
  majorDamage,
  missingComponent;

  static PenaltyType fromString(String? value) {
    return PenaltyType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => PenaltyType.lateReturn,
    );
  }
}

class PenaltyModel {
  final String id;
  final String rentalId;
  final String ownerId;
  final String userId;
  final PenaltyType type;
  final int lateDays;
  final double lateFeePerDay;
  final double damageFee;
  final double totalPenalty;
  final String? description;
  final bool isPaid;
  final DateTime createdAt;

  const PenaltyModel({
    required this.id,
    required this.rentalId,
    required this.ownerId,
    required this.userId,
    required this.type,
    this.lateDays = 0,
    this.lateFeePerDay = 0.0,
    this.damageFee = 0.0,
    required this.totalPenalty,
    this.description,
    this.isPaid = false,
    required this.createdAt,
  });

  factory PenaltyModel.fromJson(Map<String, dynamic> json) {
    return PenaltyModel(
      id: json['id'] as String? ?? '',
      rentalId: json['rental_id'] as String? ?? '',
      ownerId: json['owner_id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      type: PenaltyType.fromString(json['type'] as String?),
      lateDays: (json['late_days'] as num?)?.toInt() ?? 0,
      lateFeePerDay: (json['late_fee_per_day'] as num?)?.toDouble() ?? 0.0,
      damageFee: (json['damage_fee'] as num?)?.toDouble() ?? 0.0,
      totalPenalty: (json['total_penalty'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String?,
      isPaid: json['is_paid'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rental_id': rentalId,
      'owner_id': ownerId,
      'user_id': userId,
      'type': type.name,
      'late_days': lateDays,
      'late_fee_per_day': lateFeePerDay,
      'damage_fee': damageFee,
      'total_penalty': totalPenalty,
      'description': description,
      'is_paid': isPaid,
      'created_at': createdAt.toIso8601String(),
    };
  }

  PenaltyModel copyWith({
    String? id,
    String? rentalId,
    String? ownerId,
    String? userId,
    PenaltyType? type,
    int? lateDays,
    double? lateFeePerDay,
    double? damageFee,
    double? totalPenalty,
    String? description,
    bool? isPaid,
    DateTime? createdAt,
  }) {
    return PenaltyModel(
      id: id ?? this.id,
      rentalId: rentalId ?? this.rentalId,
      ownerId: ownerId ?? this.ownerId,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      lateDays: lateDays ?? this.lateDays,
      lateFeePerDay: lateFeePerDay ?? this.lateFeePerDay,
      damageFee: damageFee ?? this.damageFee,
      totalPenalty: totalPenalty ?? this.totalPenalty,
      description: description ?? this.description,
      isPaid: isPaid ?? this.isPaid,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
