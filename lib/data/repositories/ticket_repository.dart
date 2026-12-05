import '../models/app_user.dart';
import '../models/day_stats.dart';
import '../models/queue_ticket.dart';
import '../models/salon.dart';

class BookingException implements Exception {
  const BookingException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// مصدر بيانات الأدوار والحجوزات.
abstract class TicketRepository {
  /// الأدوار النشطة (مستني + داخل) في صالون، أو في كل الصالونات لو [salonId] فاضي.
  Stream<List<QueueTicket>> watchQueue({String? salonId});

  /// دور العميل الحالي في صالون معيّن، لو موجود.
  Stream<QueueTicket?> watchMyActiveTicket({
    required String salonId,
    required String customerId,
  });

  /// كل أدوار العميل النشطة في أي صالون.
  Stream<List<QueueTicket>> watchCustomerTickets(String customerId);

  /// حجوزات العميل اللي خلصت أو اتلغت، الأحدث الأول.
  Stream<List<QueueTicket>> watchCustomerHistory(String customerId);

  /// حجوزات النهاردة (للإدارة).
  Stream<List<QueueTicket>> watchToday({String? salonId});

  Stream<DayStats> watchDayStats({String? salonId});

  /// [scheduledAt] فاضي = حجز دلوقتي في الطابور، وإلا حجز بموعد.
  Future<QueueTicket> book({
    required Salon salon,
    required AppUser customer,
    DateTime? scheduledAt,
  });

  Future<void> cancel({required String ticketId});

  /// الحلاق بينادي اللي بعده.
  Future<void> callNext({required String salonId});

  /// زبون جاي من غير حجز.
  Future<QueueTicket> addWalkIn({
    required Salon salon,
    required String name,
    required String phone,
  });
}
