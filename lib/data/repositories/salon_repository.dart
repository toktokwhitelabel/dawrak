import '../models/salon.dart';

/// مصدر بيانات الصالونات (Firestore في الإنتاج، بيانات محلية في وضع العرض).
abstract class SalonRepository {
  Stream<List<Salon>> watchSalons();

  Future<Salon?> salonById(String id);

  /// الحلاق بيوقف/يفتح استقبال الحجوزات.
  Future<void> setBookingPaused({required String salonId, required bool paused});
}
