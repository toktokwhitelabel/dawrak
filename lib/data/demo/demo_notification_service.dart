import 'dart:async';

import '../services/notification_service.dart';

/// إشعارات محلية: السيناريو التجريبي هو اللي بيبعت التنبيه.
class DemoNotificationService implements NotificationService {
  final StreamController<QueueAlert> _alerts =
      StreamController<QueueAlert>.broadcast();

  @override
  Stream<QueueAlert> get alerts => _alerts.stream;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> subscribeToSalon(String salonId) async {}

  @override
  Future<void> unsubscribeFromSalon(String salonId) async {}

  void push(QueueAlert alert) {
    if (!_alerts.isClosed) _alerts.add(alert);
  }
}
