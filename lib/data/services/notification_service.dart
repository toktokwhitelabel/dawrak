/// إشعار "دورك قرب".
class QueueAlert {
  const QueueAlert({required this.title, required this.body, this.salonId});

  final String title;
  final String body;
  final String? salonId;
}

/// إشعارات Firebase Cloud Messaging.
abstract class NotificationService {
  Future<void> initialize();

  Stream<QueueAlert> get alerts;

  Future<void> subscribeToSalon(String salonId);

  Future<void> unsubscribeFromSalon(String salonId);
}
