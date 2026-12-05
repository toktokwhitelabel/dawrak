import '../models/queue_ticket.dart';
import '../models/salon.dart';

/// بيانات وضع العرض: صالونات في الشرقية وأدوار جاهزة.
class DemoSeed {
  const DemoSeed._();

  static DateTime _minutesAgo(int minutes) =>
      DateTime.now().subtract(Duration(minutes: minutes));

  static List<Salon> salons() => const [
        Salon(
          id: 'salon-anaka',
          name: 'صالون الأناقة',
          area: 'الزقازيق',
          address: 'شارع الجيش، أمام مسجد الفتح',
          barberName: 'محمد سعيد',
          rating: 4.8,
          reviews: 214,
          avgServiceMinutes: 18,
          priceEgp: 60,
          waitingCount: 4,
          bookingPaused: false,
          isOpen: true,
          phone: '01012345678',
        ),
        Salon(
          id: 'salon-osta-sayed',
          name: 'صالون الأسطى سيد',
          area: 'ديرب نجم',
          address: 'شارع السوق، بجوار الصيدلية',
          barberName: 'سيد إبراهيم',
          rating: 4.6,
          reviews: 132,
          avgServiceMinutes: 22,
          priceEgp: 50,
          waitingCount: 2,
          bookingPaused: false,
          isOpen: true,
          phone: '01123456789',
        ),
        Salon(
          id: 'salon-fakhama',
          name: 'صالون الفخامة',
          area: 'منيا القمح',
          address: 'ميدان الساعة، الدور الأول',
          barberName: 'أحمد فتحي',
          rating: 4.9,
          reviews: 96,
          avgServiceMinutes: 25,
          priceEgp: 80,
          waitingCount: 6,
          bookingPaused: false,
          isOpen: true,
          phone: '01234567890',
        ),
        Salon(
          id: 'salon-shabab',
          name: 'صالون الشباب',
          area: 'بلبيس',
          address: 'شارع بورسعيد',
          barberName: 'كريم عبد الله',
          rating: 4.3,
          reviews: 78,
          avgServiceMinutes: 15,
          priceEgp: 40,
          waitingCount: 0,
          bookingPaused: false,
          isOpen: true,
          phone: '01555667788',
        ),
        Salon(
          id: 'salon-salam',
          name: 'صالون السلام',
          area: 'الزقازيق',
          address: 'شارع المديرية',
          barberName: 'مصطفى حسن',
          rating: 4.5,
          reviews: 151,
          avgServiceMinutes: 20,
          priceEgp: 55,
          waitingCount: 3,
          bookingPaused: false,
          isOpen: true,
          phone: '01099887766',
        ),
      ];

  static List<QueueTicket> tickets() {
    final now = DateTime.now();
    final names = [
      'أحمد محمود',
      'كريم سامي',
      'يوسف حسن',
      'مصطفى طارق',
      'عمر فتحي',
      'إبراهيم عادل',
      'شريف منير',
      'حسام الدين',
    ];

    final tickets = <QueueTicket>[];
    var counter = 0;
    var number = 12;

    for (final salon in salons()) {
      for (var i = 0; i < salon.waitingCount; i++) {
        counter++;
        tickets.add(
          QueueTicket(
            id: 'seed-$counter',
            salonId: salon.id,
            salonName: salon.name,
            customerId: 'guest-$counter',
            customerName: names[(counter - 1) % names.length],
            customerPhone: '010000000$counter',
            number: number++,
            status: TicketStatus.waiting,
            isWalkIn: i.isOdd,
            priceEgp: salon.priceEgp,
            createdAt: _minutesAgo(8 + (salon.waitingCount - i) * salon.avgServiceMinutes),
          ),
        );
      }
    }

    // حجوزات خلصت النهاردة عشان لوحة الإدارة تبقى فيها أرقام.
    for (var i = 0; i < 9; i++) {
      final salon = salons()[i % salons().length];
      final createdAt = DateTime(now.year, now.month, now.day, 10 + i, 15);
      tickets.add(
        QueueTicket(
          id: 'done-$i',
          salonId: salon.id,
          salonName: salon.name,
          customerId: 'past-$i',
          customerName: names[i % names.length],
          customerPhone: '011110000$i',
          number: i + 1,
          status: TicketStatus.done,
          isWalkIn: false,
          priceEgp: salon.priceEgp,
          createdAt: createdAt,
          calledAt: createdAt.add(Duration(minutes: 12 + i)),
          finishedAt: createdAt.add(Duration(minutes: 12 + i + salon.avgServiceMinutes)),
        ),
      );
    }

    // سجل حجوزات العميل التجريبي نفسه، عشان تاب "حجزي" يبان فيه تاريخ.
    final pastVisits = [
      (days: 3, hour: 18, done: true, salon: salons()[0]),
      (days: 9, hour: 17, done: true, salon: salons()[2]),
      (days: 16, hour: 19, done: false, salon: salons()[1]),
    ];
    var historyNumber = 3;
    for (final visit in pastVisits) {
      final createdAt = DateTime(
        now.year,
        now.month,
        now.day - visit.days,
        visit.hour,
        30,
      );
      tickets.add(
        QueueTicket(
          id: 'history-${visit.days}',
          salonId: visit.salon.id,
          salonName: visit.salon.name,
          customerId: 'demo-user',
          customerName: 'فارس محمد',
          customerPhone: '01012345678',
          number: historyNumber--,
          status:
              visit.done ? TicketStatus.done : TicketStatus.cancelled,
          isWalkIn: false,
          priceEgp: visit.salon.priceEgp,
          createdAt: createdAt,
          calledAt: visit.done ? createdAt.add(const Duration(minutes: 9)) : null,
          finishedAt:
              visit.done ? createdAt.add(const Duration(minutes: 30)) : null,
        ),
      );
    }

    return tickets;
  }
}
