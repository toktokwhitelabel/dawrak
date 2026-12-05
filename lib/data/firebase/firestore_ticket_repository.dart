import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/day_stats_calculator.dart';
import '../models/app_user.dart';
import '../models/day_stats.dart';
import '../models/queue_ticket.dart';
import '../models/salon.dart';
import '../repositories/ticket_repository.dart';

/// الأدوار في Firestore: مجموعة `tickets`، وعدّاد `waitingCount` على الصالون.
class FirestoreTicketRepository implements TicketRepository {
  FirestoreTicketRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _tickets =>
      _db.collection('tickets');

  CollectionReference<Map<String, dynamic>> get _salons =>
      _db.collection('salons');

  @override
  Stream<List<QueueTicket>> watchQueue({String? salonId}) {
    Query<Map<String, dynamic>> query = _tickets.where(
      'status',
      whereIn: [TicketStatus.waiting.name, TicketStatus.serving.name],
    );
    if (salonId != null) {
      query = query.where('salonId', isEqualTo: salonId);
    }
    return query.snapshots().map(_mapTickets);
  }

  @override
  Stream<QueueTicket?> watchMyActiveTicket({
    required String salonId,
    required String customerId,
  }) {
    return _tickets
        .where('customerId', isEqualTo: customerId)
        .where('salonId', isEqualTo: salonId)
        .where('status', whereIn: [TicketStatus.waiting.name, TicketStatus.serving.name])
        .limit(1)
        .snapshots()
        .map((snapshot) => snapshot.docs.isEmpty
            ? null
            : QueueTicket.fromJson(snapshot.docs.first.id, snapshot.docs.first.data()));
  }

  @override
  Stream<List<QueueTicket>> watchCustomerTickets(String customerId) {
    return _tickets
        .where('customerId', isEqualTo: customerId)
        .where('status',
            whereIn: [TicketStatus.waiting.name, TicketStatus.serving.name])
        .snapshots()
        .map(_mapTickets);
  }

  @override
  Stream<List<QueueTicket>> watchCustomerHistory(String customerId) {
    return _tickets
        .where('customerId', isEqualTo: customerId)
        .where('status',
            whereIn: [TicketStatus.done.name, TicketStatus.cancelled.name])
        .snapshots()
        .map((snapshot) {
      final list = _mapTickets(snapshot)
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list.take(20).toList();
    });
  }

  @override
  Stream<List<QueueTicket>> watchToday({String? salonId}) {
    final start = DateTime.now();
    final startOfDay = DateTime(start.year, start.month, start.day);
    Query<Map<String, dynamic>> query = _tickets.where(
      'createdAt',
      isGreaterThanOrEqualTo: startOfDay.millisecondsSinceEpoch,
    );
    if (salonId != null) {
      query = query.where('salonId', isEqualTo: salonId);
    }
    return query.snapshots().map(_mapTickets);
  }

  @override
  Stream<DayStats> watchDayStats({String? salonId}) {
    return watchToday(salonId: salonId).map(
      (tickets) => DayStatsCalculator.summarize(tickets, day: DateTime.now()),
    );
  }

  @override
  Future<QueueTicket> book({
    required Salon salon,
    required AppUser customer,
    DateTime? scheduledAt,
  }) {
    return _enqueue(
      salon: salon,
      name: customer.name,
      phone: customer.phone,
      customerId: customer.id,
      isWalkIn: false,
      scheduledAt: scheduledAt,
    );
  }

  @override
  Future<QueueTicket> addWalkIn({
    required Salon salon,
    required String name,
    required String phone,
  }) {
    return _enqueue(
      salon: salon,
      name: name,
      phone: phone,
      customerId: '',
      isWalkIn: true,
    );
  }

  Future<QueueTicket> _enqueue({
    required Salon salon,
    required String name,
    required String phone,
    required String customerId,
    required bool isWalkIn,
    DateTime? scheduledAt,
  }) async {
    final salonRef = _salons.doc(salon.id);
    final ticketRef = _tickets.doc();
    final now = DateTime.now();

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(salonRef);
      final data = snapshot.data() ?? const <String, dynamic>{};
      if (data['bookingPaused'] == true) {
        throw const BookingException('الحلاق وقّف الحجز مؤقتًا');
      }
      final lastNumber = (data['lastNumber'] as num?)?.toInt() ?? 0;
      final waiting = (data['waitingCount'] as num?)?.toInt() ?? 0;

      final ticket = QueueTicket(
        id: ticketRef.id,
        salonId: salon.id,
        salonName: salon.name,
        customerId: customerId,
        customerName: name,
        customerPhone: phone,
        number: lastNumber + 1,
        status: TicketStatus.waiting,
        isWalkIn: isWalkIn,
        priceEgp: salon.priceEgp,
        createdAt: now,
        scheduledAt: scheduledAt,
      );

      transaction.set(ticketRef, ticket.toJson());
      transaction.update(salonRef, {
        // الحجز بموعد مش بيزوّد الطابور دلوقتي.
        if (scheduledAt == null) 'waitingCount': waiting + 1,
        'lastNumber': lastNumber + 1,
      });
    });

    final created = await ticketRef.get();
    return QueueTicket.fromJson(created.id, created.data() ?? const {});
  }

  @override
  Future<void> cancel({required String ticketId}) async {
    final ticketRef = _tickets.doc(ticketId);
    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(ticketRef);
      final data = snapshot.data();
      if (data == null) return;
      final ticket = QueueTicket.fromJson(snapshot.id, data);
      if (!ticket.isActive) return;

      transaction.update(ticketRef, {
        'status': TicketStatus.cancelled.name,
        'finishedAt': DateTime.now().millisecondsSinceEpoch,
      });

      final salonRef = _salons.doc(ticket.salonId);
      final salon = await transaction.get(salonRef);
      final waiting = (salon.data()?['waitingCount'] as num?)?.toInt() ?? 0;
      if (waiting > 0) {
        transaction.update(salonRef, {'waitingCount': waiting - 1});
      }
    });
  }

  @override
  Future<void> callNext({required String salonId}) async {
    final active = await _tickets
        .where('salonId', isEqualTo: salonId)
        .where('status',
            whereIn: [TicketStatus.waiting.name, TicketStatus.serving.name])
        .orderBy('createdAt')
        .get();

    final now = DateTime.now().millisecondsSinceEpoch;
    final batch = _db.batch();

    for (final doc in active.docs) {
      final ticket = QueueTicket.fromJson(doc.id, doc.data());
      if (ticket.status == TicketStatus.serving) {
        batch.update(doc.reference, {'status': TicketStatus.done.name, 'finishedAt': now});
      }
    }

    final waiting = active.docs
        .map((doc) => QueueTicket.fromJson(doc.id, doc.data()))
        .where((ticket) => ticket.status == TicketStatus.waiting)
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    if (waiting.isNotEmpty) {
      final next = waiting.first;
      batch.update(_tickets.doc(next.id), {
        'status': TicketStatus.serving.name,
        'calledAt': now,
      });
    }

    final salonRef = _salons.doc(salonId);
    final salon = await salonRef.get();
    final count = (salon.data()?['waitingCount'] as num?)?.toInt() ?? 0;
    if (count > 0) {
      batch.update(salonRef, {'waitingCount': count - 1});
    }

    await batch.commit();
  }

  List<QueueTicket> _mapTickets(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final tickets = snapshot.docs
        .map((doc) => QueueTicket.fromJson(doc.id, doc.data()))
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return tickets;
  }
}
