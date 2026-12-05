import '../data/models/day_stats.dart';
import '../data/models/queue_ticket.dart';

/// بيحوّل قائمة حجوزات لأرقام اليوم اللي بتظهر في لوحة الإدارة.
class DayStatsCalculator {
  const DayStatsCalculator._();

  static const int firstHour = 10;
  static const int lastHour = 22;

  static DayStats summarize(List<QueueTicket> tickets, {required DateTime day}) {
    final today = tickets.where((ticket) => _sameDay(ticket.createdAt, day));

    var booked = 0;
    var completed = 0;
    var cancelled = 0;
    var revenue = 0;
    var waitSum = 0;
    var waitCount = 0;
    final hourly = <int, int>{};

    for (final ticket in today) {
      booked++;
      hourly.update(ticket.createdAt.hour, (value) => value + 1, ifAbsent: () => 1);
      if (ticket.status == TicketStatus.done) {
        completed++;
        revenue += ticket.priceEgp;
      }
      if (ticket.status == TicketStatus.cancelled) {
        cancelled++;
      }
      final wait = ticket.waitMinutes;
      if (wait != null && wait >= 0) {
        waitSum += wait;
        waitCount++;
      }
    }

    return DayStats(
      booked: booked,
      completed: completed,
      cancelled: cancelled,
      revenueEgp: revenue,
      avgWaitMinutes: waitCount == 0 ? 0 : (waitSum / waitCount).round(),
      hourly: hourly,
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
