import '../data/models/queue_ticket.dart';

/// منطق الدور: الترتيب، الموقع، والوقت المتوقع.
///
/// كل الدوال هنا نقية (pure) عشان تتختبر لوحدها من غير واجهة.
class QueueEngine {
  const QueueEngine._();

  /// اللي مستنيين في صالون، مرتبين بالدور.
  static List<QueueTicket> waitingTickets(
    List<QueueTicket> tickets, {
    String? salonId,
  }) {
    final waiting = tickets
        .where((ticket) =>
            ticket.status == TicketStatus.waiting &&
            !ticket.isScheduled &&
            (salonId == null || ticket.salonId == salonId))
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return waiting;
  }

  /// حجوزات بموعد النهاردة، مرتبة بالميعاد.
  static List<QueueTicket> scheduledTickets(
    List<QueueTicket> tickets, {
    String? salonId,
  }) {
    final scheduled = tickets
        .where((ticket) =>
            ticket.isScheduled &&
            ticket.isActive &&
            (salonId == null || ticket.salonId == salonId))
        .toList()
      ..sort((a, b) => a.scheduledAt!.compareTo(b.scheduledAt!));
    return scheduled;
  }

  /// الزبون اللي جوه دلوقتي.
  static QueueTicket? servingTicket(List<QueueTicket> tickets, {String? salonId}) {
    for (final ticket in tickets) {
      if (ticket.status == TicketStatus.serving &&
          (salonId == null || ticket.salonId == salonId)) {
        return ticket;
      }
    }
    return null;
  }

  /// موقع الدور بين المستنيين (١ = أول واحد).
  static int positionOf(List<QueueTicket> tickets, String ticketId) {
    final index = waitingTickets(tickets).indexWhere((t) => t.id == ticketId);
    return index < 0 ? 0 : index + 1;
  }

  /// الوقت المتوقع بالدقايق قبل ما يجي دورك.
  static int etaMinutes({required int position, required int avgServiceMinutes}) {
    if (position <= 1) return 0;
    return (position - 1) * avgServiceMinutes;
  }
}
