import 'package:dawrak/data/models/queue_ticket.dart';
import 'package:dawrak/domain/day_stats_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

QueueTicket _ticket({
  required String id,
  required TicketStatus status,
  required DateTime createdAt,
  int price = 50,
  DateTime? calledAt,
}) {
  return QueueTicket(
    id: id,
    salonId: 'salon-1',
    salonName: 'صالون',
    customerId: 'c-$id',
    customerName: 'زبون',
    customerPhone: '01000000000',
    number: 1,
    status: status,
    isWalkIn: false,
    priceEgp: price,
    createdAt: createdAt,
    calledAt: calledAt,
  );
}

void main() {
  final day = DateTime(2026, 12, 5);

  test('بيحسب الحجوزات والإيراد والملغية', () {
    final tickets = [
      _ticket(
        id: 'a',
        status: TicketStatus.done,
        createdAt: DateTime(2026, 12, 5, 11),
        price: 60,
        calledAt: DateTime(2026, 12, 5, 11, 15),
      ),
      _ticket(
        id: 'b',
        status: TicketStatus.done,
        createdAt: DateTime(2026, 12, 5, 12),
      ),
      _ticket(
        id: 'c',
        status: TicketStatus.cancelled,
        createdAt: DateTime(2026, 12, 5, 13),
      ),
      _ticket(
        id: 'd',
        status: TicketStatus.waiting,
        createdAt: DateTime(2026, 12, 5, 14),
      ),
      _ticket(
        id: 'e',
        status: TicketStatus.done,
        createdAt: DateTime(2026, 12, 4, 14),
      ),
    ];

    final stats = DayStatsCalculator.summarize(tickets, day: day);

    expect(stats.booked, 4);
    expect(stats.completed, 2);
    expect(stats.cancelled, 1);
    expect(stats.revenueEgp, 110);
    expect(stats.hourly[11], 1);
    expect(stats.hourly[12], 1);
  });

  test('متوسط الانتظار من الحجوزات اللي اتندهت', () {
    final tickets = [
      _ticket(
        id: 'a',
        status: TicketStatus.done,
        createdAt: DateTime(2026, 12, 5, 10),
        calledAt: DateTime(2026, 12, 5, 10, 10),
      ),
      _ticket(
        id: 'b',
        status: TicketStatus.done,
        createdAt: DateTime(2026, 12, 5, 10),
        calledAt: DateTime(2026, 12, 5, 10, 30),
      ),
    ];

    expect(
      DayStatsCalculator.summarize(tickets, day: day).avgWaitMinutes,
      20,
    );
  });

  test('يوم فاضي بيرجع أصفار', () {
    final stats = DayStatsCalculator.summarize(const [], day: day);

    expect(stats.booked, 0);
    expect(stats.revenueEgp, 0);
    expect(stats.avgWaitMinutes, 0);
  });
}
