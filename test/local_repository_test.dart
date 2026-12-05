import 'package:dawrak/data/demo/demo_seed.dart';
import 'package:dawrak/data/demo/local_store.dart';
import 'package:dawrak/data/demo/local_ticket_repository.dart';
import 'package:dawrak/data/models/app_user.dart';
import 'package:dawrak/data/models/queue_ticket.dart';
import 'package:dawrak/data/repositories/ticket_repository.dart';
import 'package:dawrak/domain/queue_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late LocalStore store;
  late LocalTicketRepository repository;
  late AppUser customer;

  setUp(() {
    store = LocalStore(salons: DemoSeed.salons(), tickets: DemoSeed.tickets());
    repository = LocalTicketRepository(store);
    customer = const AppUser(
      id: 'user-1',
      name: 'فارس محمد',
      phone: '+201001234567',
    );
  });

  test('الحجز بيضيف دور آخر الطابور وبيزود العدد', () async {
    final salon = store.salons.first;
    final before = salon.waitingCount;

    final ticket = await repository.book(salon: salon, customer: customer);

    final queue = QueueEngine.waitingTickets(
      store.tickets,
      salonId: salon.id,
    );

    expect(ticket.status, TicketStatus.waiting);
    expect(store.salonById(salon.id)!.waitingCount, before + 1);
    expect(queue.last.id, ticket.id);
  });

  test('نداء التالي بيقدّم أول واحد في الطابور', () async {
    final salon = store.salons.first;

    await repository.callNext(salonId: salon.id);

    final queue = store.tickets.where((t) => t.salonId == salon.id).toList();

    expect(QueueEngine.servingTicket(queue)?.id, 'seed-1');
    expect(QueueEngine.waitingTickets(queue).first.id, 'seed-2');
  });

  test('إلغاء الحجز بيخرجه من الطابور', () async {
    final salon = store.salons.first;
    final ticket = await repository.book(salon: salon, customer: customer);

    await repository.cancel(ticketId: ticket.id);

    final after = store.tickets.firstWhere((t) => t.id == ticket.id);
    expect(after.status, TicketStatus.cancelled);
    expect(
      QueueEngine.positionOf(
        QueueEngine.waitingTickets(store.tickets, salonId: salon.id),
        ticket.id,
      ),
      0,
    );
  });

  test('الحجز بيقف لما الحلاق يوقف الحجز', () async {
    final salon = store.salons.first;
    store.replaceSalon(salon.copyWith(bookingPaused: true));

    expect(
      () => repository.book(salon: salon, customer: customer),
      throwsA(isA<BookingException>()),
    );
  });

  test('الزبون اللي من غير حجز بيدخل آخر الطابور', () async {
    final ticket = await repository.addWalkIn(
      salon: store.salons.first,
      name: 'زبون عابر',
      phone: '01000000000',
    );

    expect(ticket.isWalkIn, isTrue);
    expect(ticket.customerName, 'زبون عابر');
  });

  test('دور العميل بيبان في قايمة حجوزاته', () async {
    final salon = store.salons.first;
    await repository.book(salon: salon, customer: customer);

    final active = await repository.watchCustomerTickets(customer.id).first;

    expect(active, hasLength(1));
    expect(active.single.salonId, salon.id);
  });
}
