import 'dart:async';

import '../models/queue_ticket.dart';
import '../models/salon.dart';

/// قاعدة بيانات وهمية في الذاكرة، بتشبه شكل Firestore.
///
/// كل تعديل بيبلّغ المشتركين، فالواجهة بتتحدّث زي ما هي متصلة بسيرفر.
class LocalStore {
  LocalStore({List<Salon>? salons, List<QueueTicket>? tickets})
      : _salons = [...?salons],
        _tickets = [...?tickets];

  final List<Salon> _salons;
  final List<QueueTicket> _tickets;
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _sequence = 0;

  List<Salon> get salons => List.unmodifiable(_salons);
  List<QueueTicket> get tickets => List.unmodifiable(_tickets);

  /// بيبعت القيمة الحالية وبعدها كل تحديث.
  Stream<T> watch<T>(T Function() read) async* {
    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  Salon? salonById(String id) {
    for (final salon in _salons) {
      if (salon.id == id) return salon;
    }
    return null;
  }

  String nextId(String prefix) =>
      '$prefix-${DateTime.now().millisecondsSinceEpoch}-${_sequence++}';

  int nextNumber() {
    if (_tickets.isEmpty) return 1;
    return _tickets.map((ticket) => ticket.number).reduce((a, b) => a > b ? a : b) + 1;
  }

  void addTicket(QueueTicket ticket) {
    _tickets.add(ticket);
    _notify();
  }

  void replaceTicket(QueueTicket ticket) {
    final index = _tickets.indexWhere((item) => item.id == ticket.id);
    if (index == -1) return;
    _tickets[index] = ticket;
    _notify();
  }

  void replaceSalon(Salon salon) {
    final index = _salons.indexWhere((item) => item.id == salon.id);
    if (index == -1) return;
    _salons[index] = salon;
    _notify();
  }

  void _notify() {
    if (!_changes.isClosed) _changes.add(null);
  }

  void dispose() => _changes.close();
}
