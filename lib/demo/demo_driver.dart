import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/demo/demo_notification_service.dart';
import '../data/models/app_user.dart';
import '../data/services/notification_service.dart';
import '../state/providers.dart';

/// سيناريو العرض التلقائي اللي بيتسجل بيه فيديو الديمو.
///
/// بيشتغل بس لما التطبيق يتبني بـ `--dart-define=AUTOPLAY=true`.
/// الشاشات بتسجّل فيها الأزرار اللي السيناريو بيدوس عليها، والسيناريو
/// بيمشي بترتيب ثابت عشان الفيديو يطلع زي ما هو متخطط.
class DemoDriver {
  DemoDriver._();

  static final DemoDriver instance = DemoDriver._();

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  final Map<String, VoidCallback> _actions = <String, VoidCallback>{};
  bool _enabled = false;

  bool get enabled => _enabled;

  void attach() => _enabled = true;

  void bindAll(Map<String, VoidCallback> actions) {
    if (!_enabled) return;
    _actions.addAll(actions);
  }

  void unbindAll(List<String> keys) {
    if (!_enabled) return;
    for (final key in keys) {
      _actions.remove(key);
    }
  }

  void tap(String key) {
    final action = _actions[key];
    if (action == null) {
      debugPrint('DemoDriver: مفيش إجراء مسجّل باسم $key');
      return;
    }
    action();
  }

  Future<void> _wait(int milliseconds) =>
      Future<void>.delayed(Duration(milliseconds: milliseconds));

  Future<void> start(ProviderContainer container) async {
    if (!_enabled) return;

    await _wait(2400); // شاشة البداية
    tap('login.fill');
    await _wait(1300);
    tap('login.submit');
    await _wait(1900);
    tap('otp.fill');
    await _wait(2800);

    tap('home.openSalon');
    await _wait(3200);
    tap('salon.book');
    await _wait(1800);
    tap('sheet.confirm');
    await _wait(3600);

    final salonId = container.read(salonsProvider).value?.first.id ?? '';
    final tickets = container.read(ticketRepositoryProvider);
    final notifications = container.read(notificationServiceProvider);

    await tickets.callNext(salonId: salonId);
    await _wait(2600);
    if (notifications is DemoNotificationService) {
      notifications.push(
        const QueueAlert(
          title: 'دورك قرب',
          body: 'فاضل زبونين على دورك في صالون الأناقة',
        ),
      );
    }
    await _wait(3200);
    await tickets.callNext(salonId: salonId);
    await _wait(3400);

    _popToRoot();
    container.read(authControllerProvider.notifier).switchRole(AppUserRole.barber);
    await _wait(3200);
    tap('barber.next');
    await _wait(2600);
    tap('barber.next');
    await _wait(2600);

    tap('barber.qr');
    await _wait(3600);
    _popToRoot();

    container.read(authControllerProvider.notifier).switchRole(AppUserRole.admin);
    await _wait(7000);

    container
        .read(authControllerProvider.notifier)
        .switchRole(AppUserRole.customer);
  }

  void _popToRoot() {
    navigatorKey.currentState?.popUntil((route) => route.isFirst);
  }
}
