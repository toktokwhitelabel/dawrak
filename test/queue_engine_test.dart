import 'package:dawrak/data/models/queue_ticket.dart';
import 'package:dawrak/domain/queue_engine.dart';
import 'package:flutter_test/flutter_test.dart';

QueueTicket _ticket({
  required String id,
  required TicketStatus status,
  required int minutesAgo,
  String salonId = 'salon-1',
}) {
  return QueueTicket(
    id: id,
    salonId: salonId,
    salonName: 'صالون',
    customerId: 'c-$id',
    customerName: 'زبون',
    customerPhone: '01000000000',
    number: 1,
    status: status,
    isWalkIn: false,
    priceEgp: 50,
    createdAt: DateTime.now().subtract(Duration(minutes: minutesAgo)),
  );
}

void main() {
  test('بيرتب المستنيين بالأقدم أولاً', () {
    final tickets = [
      _ticket(id: 'b', status: TicketStatus.waiting, minutesAgo: 5),
      _ticket(id: 'a', status: TicketStatus.waiting, minutesAgo: 20),
      _ticket(id: 'c', status: TicketStatus.waiting, minutesAgo: 1),
    ];

    final waiting = QueueEngine.waitingTickets(tickets);

    expect(waiting.map((ticket) => ticket.id).toList(), ['a', 'b', 'c']);
  });

  test('بيتجاهل اللي خلصوا والملغيين', () {
    final tickets = [
      _ticket(id: 'a', status: TicketStatus.done, minutesAgo: 30),
      _ticket(id: 'b', status: TicketStatus.cancelled, minutesAgo: 20),
      _ticket(id: 'c', status: TicketStatus.waiting, minutesAgo: 10),
    ];

    expect(QueueEngine.waitingTickets(tickets).single.id, 'c');
  });

  test('بيفلتر حسب الصالون', () {
    final tickets = [
      _ticket(id: 'a', status: TicketStatus.waiting, minutesAgo: 5),
      _ticket(
        id: 'b',
        status: TicketStatus.waiting,
        minutesAgo: 3,
        salonId: 'salon-2',
      ),
    ];

    expect(
      QueueEngine.waitingTickets(tickets, salonId: 'salon-2').single.id,
      'b',
    );
  });

  test('مكان الدور بيبدأ من واحد', () {
    final tickets = [
      _ticket(id: 'a', status: TicketStatus.waiting, minutesAgo: 20),
      _ticket(id: 'b', status: TicketStatus.waiting, minutesAgo: 10),
    ];

    expect(QueueEngine.positionOf(tickets, 'a'), 1);
    expect(QueueEngine.positionOf(tickets, 'b'), 2);
    expect(QueueEngine.positionOf(tickets, 'missing'), 0);
  });

  test('الوقت المتوقع = عدد اللي قبلك × متوسط الحلقة', () {
    expect(QueueEngine.etaMinutes(position: 1, avgServiceMinutes: 20), 0);
    expect(QueueEngine.etaMinutes(position: 4, avgServiceMinutes: 18), 54);
    expect(QueueEngine.etaMinutes(position: 0, avgServiceMinutes: 18), 0);
  });

  test('بيجيب الزبون اللي جوه دلوقتي', () {
    final tickets = [
      _ticket(id: 'a', status: TicketStatus.serving, minutesAgo: 25),
      _ticket(id: 'b', status: TicketStatus.waiting, minutesAgo: 10),
    ];

    expect(QueueEngine.servingTicket(tickets)?.id, 'a');
  });
}
