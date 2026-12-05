import '../models/salon.dart';
import '../repositories/salon_repository.dart';
import 'local_store.dart';

class LocalSalonRepository implements SalonRepository {
  LocalSalonRepository(this._store);

  final LocalStore _store;

  @override
  Stream<List<Salon>> watchSalons() => _store.watch(() => _store.salons);

  @override
  Future<Salon?> salonById(String id) async => _store.salonById(id);

  @override
  Future<void> setBookingPaused({
    required String salonId,
    required bool paused,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final salon = _store.salonById(salonId);
    if (salon == null) return;
    _store.replaceSalon(salon.copyWith(bookingPaused: paused));
  }
}
