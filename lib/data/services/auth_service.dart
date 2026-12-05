import '../models/app_user.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// تسجيل الدخول برقم الموبايل وكود التحقق.
abstract class AuthService {
  AppUser? get currentUser;

  Stream<AppUser?> get userChanges;

  /// بيبعت كود التحقق ويرجع معرّف عملية التحقق.
  Future<String> requestCode(String phone);

  Future<AppUser> verifyCode({
    required String verificationId,
    required String code,
    required String phone,
  });

  Future<void> signOut();
}
