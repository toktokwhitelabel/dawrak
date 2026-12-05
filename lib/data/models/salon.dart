/// صالون حلاقة مسجّل في التطبيق.
class Salon {
  const Salon({
    required this.id,
    required this.name,
    required this.area,
    required this.address,
    required this.barberName,
    required this.rating,
    required this.reviews,
    required this.avgServiceMinutes,
    required this.priceEgp,
    required this.waitingCount,
    required this.bookingPaused,
    required this.isOpen,
    required this.phone,
  });

  final String id;
  final String name;
  final String area;
  final String address;
  final String barberName;
  final double rating;
  final int reviews;
  final int avgServiceMinutes;
  final int priceEgp;

  /// عدد اللي مستنيين دلوقتي (بيتحدّث مع كل حجز أو نداء للزبون اللي بعده).
  final int waitingCount;

  /// الحلاق وقّف استقبال الحجوزات مؤقتًا.
  final bool bookingPaused;
  final bool isOpen;
  final String phone;

  bool get isBusy => waitingCount >= 4;

  bool get canBook => isOpen && !bookingPaused;

  Salon copyWith({
    String? name,
    String? area,
    String? address,
    String? barberName,
    double? rating,
    int? reviews,
    int? avgServiceMinutes,
    int? priceEgp,
    int? waitingCount,
    bool? bookingPaused,
    bool? isOpen,
    String? phone,
  }) {
    return Salon(
      id: id,
      name: name ?? this.name,
      area: area ?? this.area,
      address: address ?? this.address,
      barberName: barberName ?? this.barberName,
      rating: rating ?? this.rating,
      reviews: reviews ?? this.reviews,
      avgServiceMinutes: avgServiceMinutes ?? this.avgServiceMinutes,
      priceEgp: priceEgp ?? this.priceEgp,
      waitingCount: waitingCount ?? this.waitingCount,
      bookingPaused: bookingPaused ?? this.bookingPaused,
      isOpen: isOpen ?? this.isOpen,
      phone: phone ?? this.phone,
    );
  }

  factory Salon.fromJson(String id, Map<String, dynamic> json) {
    return Salon(
      id: id,
      name: json['name'] as String? ?? '',
      area: json['area'] as String? ?? '',
      address: json['address'] as String? ?? '',
      barberName: json['barberName'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviews: (json['reviews'] as num?)?.toInt() ?? 0,
      avgServiceMinutes: (json['avgServiceMinutes'] as num?)?.toInt() ?? 20,
      priceEgp: (json['priceEgp'] as num?)?.toInt() ?? 0,
      waitingCount: (json['waitingCount'] as num?)?.toInt() ?? 0,
      bookingPaused: json['bookingPaused'] as bool? ?? false,
      isOpen: json['isOpen'] as bool? ?? true,
      phone: json['phone'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'area': area,
        'address': address,
        'barberName': barberName,
        'rating': rating,
        'reviews': reviews,
        'avgServiceMinutes': avgServiceMinutes,
        'priceEgp': priceEgp,
        'waitingCount': waitingCount,
        'bookingPaused': bookingPaused,
        'isOpen': isOpen,
        'phone': phone,
      };
}
