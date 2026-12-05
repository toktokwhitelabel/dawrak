import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/salon.dart';
import '../repositories/salon_repository.dart';

/// صالونات من Firestore: مجموعة `salons`.
class FirestoreSalonRepository implements SalonRepository {
  FirestoreSalonRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _salons =>
      _db.collection('salons');

  @override
  Stream<List<Salon>> watchSalons() {
    return _salons.snapshots().map((snapshot) {
      final salons = snapshot.docs
          .map((doc) => Salon.fromJson(doc.id, doc.data()))
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      return salons;
    });
  }

  @override
  Future<Salon?> salonById(String id) async {
    final doc = await _salons.doc(id).get();
    final data = doc.data();
    if (data == null) return null;
    return Salon.fromJson(doc.id, data);
  }

  @override
  Future<void> setBookingPaused({
    required String salonId,
    required bool paused,
  }) {
    return _salons.doc(salonId).update({'bookingPaused': paused});
  }
}
