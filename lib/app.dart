import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'data/models/app_user.dart';
import 'demo/demo_driver.dart';
import 'features/admin/admin_dashboard_screen.dart';
import 'features/auth/phone_login_screen.dart';
import 'features/barber/barber_panel_screen.dart';
import 'features/shell/customer_shell.dart';
import 'features/splash/splash_screen.dart';
import 'state/auth_controller.dart';
import 'state/providers.dart';

class DawrakApp extends ConsumerStatefulWidget {
  const DawrakApp({super.key});

  @override
  ConsumerState<DawrakApp> createState() => _DawrakAppState();
}

class _DawrakAppState extends ConsumerState<DawrakApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!ref.read(appConfigProvider).autoplay) return;
      DemoDriver.instance.start(ProviderScope.containerOf(context));
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'دورك',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: const Locale('ar', 'EG'),
      supportedLocales: const [Locale('ar', 'EG')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      navigatorKey: DemoDriver.instance.navigatorKey,
      home: const RootGate(),
    );
  }
}

/// بيختار الشاشة حسب حالة الدخول ونوع الاستخدام.
class RootGate extends ConsumerWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boot = ref.watch(appBootProvider);
    final auth = ref.watch(authControllerProvider);

    Widget child;
    String key;

    if (!boot.hasValue || auth.status == AuthStatus.checking) {
      child = const SplashScreen();
      key = 'splash';
    } else if (!auth.isSignedIn) {
      child = const PhoneLoginScreen();
      key = 'login';
    } else {
      final user = auth.user!;
      switch (user.role) {
        case AppUserRole.customer:
          child = const CustomerShell();
          key = 'customer';
        case AppUserRole.barber:
          child = BarberPanelScreen(salonId: user.salonId ?? '');
          key = 'barber';
        case AppUserRole.admin:
          child = const AdminDashboardScreen();
          key = 'admin';
      }
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 380),
      switchInCurve: Curves.easeOutCubic,
      child: KeyedSubtree(key: ValueKey<String>(key), child: child),
    );
  }
}
