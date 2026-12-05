/// ملخص أرقام اليوم لصالون.
class DayStats {
  const DayStats({
    required this.booked,
    required this.completed,
    required this.cancelled,
    required this.revenueEgp,
    required this.avgWaitMinutes,
    required this.hourly,
  });

  final int booked;
  final int completed;
  final int cancelled;
  final int revenueEgp;
  final int avgWaitMinutes;

  /// عدد الحجوزات لكل ساعة، مفتاح الخريطة هو الساعة (١٠ … ٢٢).
  final Map<int, int> hourly;

  int get waiting => booked - completed - cancelled;

  static const DayStats empty = DayStats(
    booked: 0,
    completed: 0,
    cancelled: 0,
    revenueEgp: 0,
    avgWaitMinutes: 0,
    hourly: {},
  );
}
