import 'package:flutter_riverpod/flutter_riverpod.dart';

/// إعدادات التشغيل: هل التطبيق متصل بـ Firebase ولا شغال ببيانات تجريبية.
///
/// القيم بتيجي من `--dart-define`:
///   FIREBASE=true  → يتصل بـ Firebase (محتاج `flutterfire configure` الأول)
///   AUTOPLAY=true  → سيناريو عرض تلقائي (بيتسجل بيه فيديو الديمو)
class AppConfig {
  const AppConfig({
    required this.demoMode,
    this.autoplay = false,
    this.firebaseReady = false,
  });

  /// التطبيق بيشتغل ببيانات محلية بدل Firebase.
  final bool demoMode;

  /// سيناريو عرض تلقائي للفيديو.
  final bool autoplay;

  /// Firebase اتهيّأ فعلاً.
  final bool firebaseReady;

  static const bool _firebaseRequested = bool.fromEnvironment('FIREBASE');
  static const bool _autoplay = bool.fromEnvironment('AUTOPLAY');

  factory AppConfig.fromEnvironment() => AppConfig(
        demoMode: !_firebaseRequested,
        autoplay: _autoplay,
      );

  AppConfig copyWith({bool? demoMode, bool? autoplay, bool? firebaseReady}) {
    return AppConfig(
      demoMode: demoMode ?? this.demoMode,
      autoplay: autoplay ?? this.autoplay,
      firebaseReady: firebaseReady ?? this.firebaseReady,
    );
  }
}

final appConfigProvider = Provider<AppConfig>(
  (ref) => throw UnimplementedError('appConfigProvider لازم يتحط في main()'),
);
