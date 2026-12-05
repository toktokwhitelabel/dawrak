import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'firebase_options.dart';

/// بيهيّأ Firebase، ولو الإعداد ناقص بيرجع false عشان التطبيق يكمل بوضع العرض.
class FirebaseBootstrap {
  const FirebaseBootstrap._();

  static Future<bool> initialize() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      return true;
    } catch (error) {
      debugPrint('Firebase initialization skipped: $error');
      return false;
    }
  }
}
