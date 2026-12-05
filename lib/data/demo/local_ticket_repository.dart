import '../../domain/day_stats_calculator.dart';
import '../../domain/queue_engine.dart';
import '../models/app_user.dart';
import '../models/day_stats.dart';
import '../models/queue_ticket.dart';
import '../models/salon.dart';
import '../repositories/ticket_repository.dart';
import 'local_store.dart';

class LocalTicketRepository implements TicketRepository {
  LocalTicketRepository(this._store);

  final LocalStore _store;

  @override
  Stream<List<QueueTicket>> watchQueue({String? salonId}) {
    return _store.watch(() => _active(salonId));
  }

  @override
  Stream<QueueTicket?> watchMyActiveTicket({
    required String salonId,
    required String customerId,
  }) {
    return _store.watch(() {
      for (final ticket in _active(salonId)) {
        if (ticket.customerId == customerId) return ticket;
      }
      return null;
    });
  }

  @override
  Stream<List<QueueTicket>> watchCustomerTickets(String customerId) {
    return _store.watch(
      () => _store.tickets
          .where((ticket) => ticket.isActive && ticket.customerId == customerId)
          .toList(),
    );
  }

  @override
  Stream<List<QueueTicket>> watchCustomerHistory(String customerId) {
    return _store.watch(() {
      final history = _store.tickets
          .where((ticket) => !ticket.isActive && ticket.customerId == customerId)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return history.take(20).toList();
    });
  }

  @override
  Stream<List<QueueTicket>> watchToday({String? salonId}) {
    return _store.watch(() => _today(salonId));
  }

  @override
  Stream<DayStats> watchDayStats({String? salonId}) {
    return _store.watch(
      () => DayStatsCalculator.summarize(_today(salonId), day: DateTime.now()),
    );
  }

  @override
  Future<QueueTicket> book({
    required Salon salon,
    required AppUser customer,
    DateTime? scheduledAt,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final current = _store.salonById(salon.id) ?? salon;
    if (!current.canBook) {
      throw const BookingException('الحجز متوقف مؤقتًا في الصالون ده');
    }
    final ticket = QueueTicket(
      id: _store.nextId('ticket'),
      salonId: current.id,
      salonName: current.name,
      customerId: customer.id,
      customerName: customer.name,
      customerPhone: customer.phone,
      number: _store.nextNumber(),
      status: TicketStatus.waiting,
      isWalkIn: false,
      priceEgp: current.priceEgp,
      createdAt: DateTime.now(),
      scheduledAt: scheduledAt,
    );
    _store.addTicket(ticket);
    // الحجز بموعد مش بيزوّد الطابور دلوقتي.
    if (scheduledAt == null) {
      _store.replaceSalon(
        current.copyWith(waitingCount: current.waitingCount + 1),
      );
    }
    return ticket;
  }

  @override
  Future<void> cancel({required String ticketId}) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final ticket = _ticketById(ticketId);
    if (ticket == null) return;
    _store.replaceTicket(ticket.copyWith(status: TicketStatus.cancelled));
    _decreaseWaiting(ticket.salonId);
  }

  @override
  Future<void> callNext({required String salonId}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final queue = _store.tickets.where((t) => t.salonId == salonId).toList();
    final now = DateTime.now();

    final serving = QueueEngine.servingTicket(queue, salonId: salonId);
    if (serving != null) {
      _store.replaceTicket(
        serving.copyWith(status: TicketStatus.done, finishedAt: now),
      );
    }

    final waiting = QueueEngine.waitingTickets(queue, salonId: salonId);
    if (waiting.isNotEmpty) {
      _store.replaceTicket(
        waiting.first.copyWith(status: TicketStatus.serving, calledAt: now),
      );
    }

    _decreaseWaiting(salonId);
  }

  @override
  Future<QueueTicket> addWalkIn({
    required Salon salon,
    required String name,
    required String phone,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final current = _store.salonById(salon.id) ?? salon;
    final ticket = QueueTicket(
      id: _store.nextId('ticket'),
      salonId: current.id,
      salonName: current.name,
      customerId: _store.nextId('walkin'),
      customerName: name,
      customerPhone: phone,
      number: _store.nextNumber(),
      status: TicketStatus.waiting,
      isWalkIn: true,
      priceEgp: current.priceEgp,
      createdAt: DateTime.now(),
    );
    _store.addTicket(ticket);
    _store.replaceSalon(
      current.copyWith(waitingCount: current.waitingCount + 1),
    );
    return ticket;
  }

  List<QueueTicket> _active(String? salonId) {
    final tickets = _store.tickets
        .where((ticket) =>
            ticket.isActive && (salonId == null || ticket.salonId == salonId))
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return tickets;
  }

  List<QueueTicket> _today(String? salonId) {
    final now = DateTime.now();
    final tickets = _store.tickets
        .where((ticket) =>
            (salonId == null || ticket.salonId == salonId) &&
            ticket.createdAt.year == now.year &&
            ticket.createdAt.month == now.month &&
            ticket.createdAt.day == now.day)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return tickets;
  }

  QueueTicket? _ticketById(String id) {
    for (final ticket in _store.tickets) {
      if (ticket.id == id) return ticket;
    }
    return null;
  }

  void _decreaseWaiting(String salonId) {
    final salon = _store.salonById(salonId);
    if (salon == null) return;
    final next = salon.waitingCount > 0 ? salon.waitingCount - 1 : 0;
    _store.replaceSalon(salon.copyWith(waitingCount: next));
  }
}
