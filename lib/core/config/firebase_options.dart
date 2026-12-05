// ملف الإعداد ده بيتملى أوتوماتيك بأمر:
//
//   dart pub global activate flutterfire_cli
//   flutterfire configure
//
// القيم اللي تحت مجرد أسماء بديلة (placeholders) عشان المشروع يتحلل
// ويتشغل في وضع العرض من غير حساب Firebase.
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    throw UnimplementedError(
      'Firebase مش متظبط. شغّل flutterfire configure وبعدين ابني بـ --dart-define=FIREBASE=true',
    );
  }
}
