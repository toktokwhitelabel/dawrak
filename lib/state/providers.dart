import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_config.dart';
import '../data/demo/demo_auth_service.dart';
import '../data/demo/demo_notification_service.dart';
import '../data/demo/demo_seed.dart';
import '../data/demo/local_salon_repository.dart';
import '../data/demo/local_store.dart';
import '../data/demo/local_ticket_repository.dart';
import '../data/firebase/fcm_notification_service.dart';
import '../data/firebase/firebase_auth_service.dart';
import '../data/firebase/firestore_salon_repository.dart';
import '../data/firebase/firestore_ticket_repository.dart';
import '../data/models/day_stats.dart';
import '../data/models/queue_ticket.dart';
import '../data/models/salon.dart';
import '../data/repositories/salon_repository.dart';
import '../data/repositories/ticket_repository.dart';
import '../data/services/auth_service.dart';
import '../data/services/notification_service.dart';
import 'auth_controller.dart';

/// مخزن البيانات المحلي (وضع العرض).
final localStoreProvider = Provider<LocalStore>((ref) {
  final store = LocalStore(
    salons: DemoSeed.salons(),
    tickets: DemoSeed.tickets(),
  );
  ref.onDispose(store.dispose);
  return store;
});

final authServiceProvider = Provider<AuthService>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.demoMode) return DemoAuthService();
  return FirebaseAuthService();
});

final salonRepositoryProvider = Provider<SalonRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.demoMode) {
    return LocalSalonRepository(ref.watch(localStoreProvider));
  }
  return FirestoreSalonRepository();
});

final ticketRepositoryProvider = Provider<TicketRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.demoMode) {
    return LocalTicketRepository(ref.watch(localStoreProvider));
  }
  return FirestoreTicketRepository();
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.demoMode) return DemoNotificationService();
  return FcmNotificationService();
});

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);

final salonsProvider = StreamProvider<List<Salon>>((ref) {
  return ref.watch(salonRepositoryProvider).watchSalons();
});

final salonByIdProvider = Provider.family<Salon?, String>((ref, salonId) {
  final salons = ref.watch(salonsProvider).value ?? const <Salon>[];
  for (final salon in salons) {
    if (salon.id == salonId) return salon;
  }
  return null;
});

final salonQueueProvider =
    StreamProvider.family<List<QueueTicket>, String>((ref, salonId) {
  return ref.watch(ticketRepositoryProvider).watchQueue(salonId: salonId);
});

typedef MyTicketArgs = ({String salonId, String customerId});

final myTicketProvider =
    StreamProvider.family<QueueTicket?, MyTicketArgs>((ref, args) {
  return ref.watch(ticketRepositoryProvider).watchMyActiveTicket(
        salonId: args.salonId,
        customerId: args.customerId,
      );
});

final myTicketsProvider =
    StreamProvider.family<List<QueueTicket>, String>((ref, customerId) {
  return ref.watch(ticketRepositoryProvider).watchCustomerTickets(customerId);
});

/// حجوزات العميل القديمة (خلصت أو اتلغت).
final myHistoryProvider =
    StreamProvider.family<List<QueueTicket>, String>((ref, customerId) {
  return ref.watch(ticketRepositoryProvider).watchCustomerHistory(customerId);
});

final dayStatsProvider =
    StreamProvider.family<DayStats, String?>((ref, salonId) {
  return ref.watch(ticketRepositoryProvider).watchDayStats(salonId: salonId);
});

final todayTicketsProvider =
    StreamProvider.family<List<QueueTicket>, String?>((ref, salonId) {
  return ref.watch(ticketRepositoryProvider).watchToday(salonId: salonId);
});

/// وقت بدء التطبيق: بيدي شاشة البداية فرصة تبان وهي بتحمّل.
final appBootProvider = FutureProvider<void>((ref) async {
  await Future<void>.delayed(const Duration(milliseconds: 1500));
});

/// فلتر المنطقة في قائمة الصالونات (null = كل المناطق).
final areaFilterProvider = StateProvider<String?>((ref) => null);

/// التاب المفتوح في شاشة العميل.
final homeTabProvider = StateProvider<int>((ref) => 0);
