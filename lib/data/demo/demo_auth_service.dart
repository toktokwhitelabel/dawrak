import 'dart:async';

import '../models/app_user.dart';
import '../services/auth_service.dart';

/// تسجيل دخول وهمي: الكود دايمًا ١٢٣٤.
class DemoAuthService implements AuthService {
  static const String demoCode = '1234';
  static const String demoSalonId = 'salon-anaka';

  final StreamController<AppUser?> _users = StreamController<AppUser?>.broadcast();
  AppUser? _user;

  @override
  AppUser? get currentUser => _user;

  @override
  Stream<AppUser?> get userChanges async* {
    yield _user;
    yield* _users.stream;
  }

  @override
  Future<String> requestCode(String phone) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return 'demo-verification-$phone';
  }

  @override
  Future<AppUser> verifyCode({
    required String verificationId,
    required String code,
    required String phone,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (code != demoCode) {
      throw const AuthException('الكود غلط، جرّب تاني');
    }
    final user = AppUser(
      id: 'demo-user',
      name: 'فارس محمد',
      phone: phone,
      role: AppUserRole.customer,
      salonId: demoSalonId,
    );
    _user = user;
    _users.add(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _users.add(null);
  }
}
