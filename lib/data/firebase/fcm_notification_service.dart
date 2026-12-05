import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';

import '../services/notification_service.dart';

/// إشعارات "دورك قرب" عن طريق Firebase Cloud Messaging.
///
/// كل صالون له topic باسم `salon_<id>`، والحلاق بيبعت الإشعار لما يبقى
/// فاضل زبونين قبلك.
class FcmNotificationService implements NotificationService {
  FcmNotificationService({FirebaseMessaging? messaging})
      : _messaging = messaging ?? FirebaseMessaging.instance;

  final FirebaseMessaging _messaging;
  final StreamController<QueueAlert> _alerts =
      StreamController<QueueAlert>.broadcast();
  StreamSubscription<RemoteMessage>? _subscription;

  @override
  Stream<QueueAlert> get alerts => _alerts.stream;

  @override
  Future<void> initialize() async {
    await _messaging.requestPermission(alert: true, badge: true, sound: true);
    _subscription ??= FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      _alerts.add(
        QueueAlert(
          title: notification?.title ?? 'دورك قرب',
          body: notification?.body ?? 'فاضل زبونين على دورك',
          salonId: message.data['salonId'] as String?,
        ),
      );
    });
  }

  @override
  Future<void> subscribeToSalon(String salonId) =>
      _messaging.subscribeToTopic('salon_$salonId');

  @override
  Future<void> unsubscribeFromSalon(String salonId) =>
      _messaging.unsubscribeFromTopic('salon_$salonId');

  Future<void> dispose() async {
    await _subscription?.cancel();
    await _alerts.close();
  }
}
