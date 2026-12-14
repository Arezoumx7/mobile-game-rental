class BoardGameModel {
  final String id;
  final String ownerId;
  final String title;
  final String description;
  final String category;
  final int minPlayers;
  final int maxPlayers;
  final int durationMinutes;
  final double pricePerDay;
  final double depositAmount;
  final double purchasePrice; // Untuk kalkulator ROI / BEP Owner
  final bool isIndoorRecommended; // Untuk rekomendasi cuaca hujan
  final bool isAvailable;
  final int stock;
  final String? imageUrl;
  final List<DateTime> blockedDates; // Tanggal libur / maintenance dari Owner

  const BoardGameModel({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.description,
    required this.category,
    required this.minPlayers,
    required this.maxPlayers,
    required this.durationMinutes,
    required this.pricePerDay,
    required this.depositAmount,
    required this.purchasePrice,
    this.isIndoorRecommended = true,
    this.isAvailable = true,
    this.stock = 1,
    this.imageUrl,
    this.blockedDates = const [],
  });

  factory BoardGameModel.fromJson(Map<String, dynamic> json) {
    final rawBlocked = json['blocked_dates'] as List<dynamic>? ?? [];
    return BoardGameModel(
      id: json['id'] as String? ?? '',
      ownerId: json['owner_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'Strategy',
      minPlayers: (json['min_players'] as num?)?.toInt() ?? 2,
      maxPlayers: (json['max_players'] as num?)?.toInt() ?? 4,
      durationMinutes: (json['duration_minutes'] as num?)?.toInt() ?? 60,
      pricePerDay: (json['price_per_day'] as num?)?.toDouble() ?? 0.0,
      depositAmount: (json['deposit_amount'] as num?)?.toDouble() ?? 0.0,
      purchasePrice: (json['purchase_price'] as num?)?.toDouble() ?? 0.0,
      isIndoorRecommended: json['is_indoor_recommended'] as bool? ?? true,
      isAvailable: json['is_available'] as bool? ?? true,
      stock: (json['stock'] as num?)?.toInt() ?? 1,
      imageUrl: json['image_url'] as String?,
      blockedDates: rawBlocked
          .map((e) => DateTime.tryParse(e.toString()))
          .whereType<DateTime>()
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'title': title,
      'description': description,
      'category': category,
      'min_players': minPlayers,
      'max_players': maxPlayers,
      'duration_minutes': durationMinutes,
      'price_per_day': pricePerDay,
      'deposit_amount': depositAmount,
      'purchase_price': purchasePrice,
      'is_indoor_recommended': isIndoorRecommended,
      'is_available': isAvailable,
      'stock': stock,
      'image_url': imageUrl,
      'blocked_dates': blockedDates.map((d) => d.toIso8601String()).toList(),
    };
  }

  BoardGameModel copyWith({
    String? id,
    String? ownerId,
    String? title,
    String? description,
    String? category,
    int? minPlayers,
    int? maxPlayers,
    int? durationMinutes,
    double? pricePerDay,
    double? depositAmount,
    double? purchasePrice,
    bool? isIndoorRecommended,
    bool? isAvailable,
    int? stock,
    String? imageUrl,
    List<DateTime>? blockedDates,
  }) {
    return BoardGameModel(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      minPlayers: minPlayers ?? this.minPlayers,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      pricePerDay: pricePerDay ?? this.pricePerDay,
      depositAmount: depositAmount ?? this.depositAmount,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      isIndoorRecommended: isIndoorRecommended ?? this.isIndoorRecommended,
      isAvailable: isAvailable ?? this.isAvailable,
      stock: stock ?? this.stock,
      imageUrl: imageUrl ?? this.imageUrl,
      blockedDates: blockedDates ?? this.blockedDates,
    );
  }
}
