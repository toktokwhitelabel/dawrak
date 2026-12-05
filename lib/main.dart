import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/config/firebase_bootstrap.dart';
import 'demo/demo_driver.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var config = AppConfig.fromEnvironment();
  if (!config.demoMode) {
    final ready = await FirebaseBootstrap.initialize();
    config = config.copyWith(demoMode: !ready, firebaseReady: ready);
  }

  if (config.autoplay) {
    DemoDriver.instance.attach();
  }

  runApp(
    ProviderScope(
      overrides: [appConfigProvider.overrideWithValue(config)],
      child: const DawrakApp(),
    ),
  );
}
