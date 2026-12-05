/// حالة الدور.
enum TicketStatus {
  waiting('مستني'),
  serving('داخل دلوقتي'),
  done('خلص'),
  cancelled('ملغي');

  const TicketStatus(this.label);

  final String label;

  static TicketStatus fromName(String? value) {
    return TicketStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => TicketStatus.waiting,
    );
  }
}

/// دور واحد في صالون: حجز من التطبيق أو زبون جاي من غير حجز.
class QueueTicket {
  const QueueTicket({
    required this.id,
    required this.salonId,
    required this.salonName,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.number,
    required this.status,
    required this.isWalkIn,
    required this.priceEgp,
    required this.createdAt,
    this.scheduledAt,
    this.calledAt,
    this.finishedAt,
  });

  final String id;
  final String salonId;
  final String salonName;
  final String customerId;
  final String customerName;
  final String customerPhone;

  /// رقم الدور في اليوم.
  final int number;
  final TicketStatus status;
  final bool isWalkIn;
  final int priceEgp;
  final DateTime createdAt;

  /// ميعاد الحجز المسبق. null يعني حجز "دلوقتي" واقف في الطابور.
  final DateTime? scheduledAt;
  final DateTime? calledAt;
  final DateTime? finishedAt;

  bool get isActive =>
      status == TicketStatus.waiting || status == TicketStatus.serving;

  /// حجز بموعد مش واقف في الطابور دلوقتي.
  bool get isScheduled => scheduledAt != null;

  int? get waitMinutes {
    final end = calledAt ?? finishedAt;
    if (end == null) return null;
    return end.difference(createdAt).inMinutes;
  }

  QueueTicket copyWith({
    TicketStatus? status,
    int? number,
    DateTime? scheduledAt,
    DateTime? calledAt,
    DateTime? finishedAt,
  }) {
    return QueueTicket(
      id: id,
      salonId: salonId,
      salonName: salonName,
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      number: number ?? this.number,
      status: status ?? this.status,
      isWalkIn: isWalkIn,
      priceEgp: priceEgp,
      createdAt: createdAt,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      calledAt: calledAt ?? this.calledAt,
      finishedAt: finishedAt ?? this.finishedAt,
    );
  }

  factory QueueTicket.fromJson(String id, Map<String, dynamic> json) {
    return QueueTicket(
      id: id,
      salonId: json['salonId'] as String? ?? '',
      salonName: json['salonName'] as String? ?? '',
      customerId: json['customerId'] as String? ?? '',
      customerName: json['customerName'] as String? ?? '',
      customerPhone: json['customerPhone'] as String? ?? '',
      number: (json['number'] as num?)?.toInt() ?? 0,
      status: TicketStatus.fromName(json['status'] as String?),
      isWalkIn: json['isWalkIn'] as bool? ?? false,
      priceEgp: (json['priceEgp'] as num?)?.toInt() ?? 0,
      createdAt: _readDate(json['createdAt']),
      scheduledAt:
          json['scheduledAt'] == null ? null : _readDate(json['scheduledAt']),
      calledAt: json['calledAt'] == null ? null : _readDate(json['calledAt']),
      finishedAt:
          json['finishedAt'] == null ? null : _readDate(json['finishedAt']),
    );
  }

  Map<String, dynamic> toJson() => {
        'salonId': salonId,
        'salonName': salonName,
        'customerId': customerId,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'number': number,
        'status': status.name,
        'isWalkIn': isWalkIn,
        'priceEgp': priceEgp,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'scheduledAt': scheduledAt?.millisecondsSinceEpoch,
        'calledAt': calledAt?.millisecondsSinceEpoch,
        'finishedAt': finishedAt?.millisecondsSinceEpoch,
      };

  static DateTime _readDate(Object? value) {
    if (value is DateTime) return value;
    if (value is num) return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    if (value is Map && value['seconds'] is num) {
      return DateTime.fromMillisecondsSinceEpoch(
        (value['seconds'] as num).toInt() * 1000,
      );
    }
    // Firestore Timestamp
    try {
      final dynamic timestamp = value;
      return timestamp.toDate() as DateTime;
    } catch (_) {
      return DateTime.now();
    }
  }
}
