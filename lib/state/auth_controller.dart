import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/app_user.dart';
import '../data/services/auth_service.dart';
import 'providers.dart';

enum AuthStatus { checking, signedOut, signedIn }

class AuthState {
  const AuthState({
    this.status = AuthStatus.checking,
    this.user,
    this.pendingPhone,
    this.verificationId,
    this.error,
    this.busy = false,
  });

  final AuthStatus status;
  final AppUser? user;
  final String? pendingPhone;
  final String? verificationId;
  final String? error;
  final bool busy;

  bool get isSignedIn => status == AuthStatus.signedIn && user != null;

  AuthState copyWith({
    AuthStatus? status,
    AppUser? user,
    String? pendingPhone,
    String? verificationId,
    String? error,
    bool? busy,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      pendingPhone: pendingPhone ?? this.pendingPhone,
      verificationId: verificationId ?? this.verificationId,
      error: clearError ? null : (error ?? this.error),
      busy: busy ?? this.busy,
    );
  }
}

/// بيدير تسجيل الدخول بالكود وتغيير نوع الاستخدام.
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    final service = ref.watch(authServiceProvider);
    final subscription = service.userChanges.listen((user) {
      if (user == null) return;
      state = state.copyWith(status: AuthStatus.signedIn, user: user);
    });
    ref.onDispose(subscription.cancel);

    final current = service.currentUser;
    return AuthState(
      status: current == null ? AuthStatus.signedOut : AuthStatus.signedIn,
      user: current,
    );
  }

  Future<void> sendCode(String rawPhone) async {
    final phone = normalizePhone(rawPhone);
    if (phone == null) {
      state = state.copyWith(error: 'اكتب رقم موبايل مصري صحيح');
      return;
    }
    state = state.copyWith(busy: true, clearError: true, pendingPhone: phone);
    try {
      final verificationId =
          await ref.read(authServiceProvider).requestCode(phone);
      state = state.copyWith(
        busy: false,
        verificationId: verificationId,
        pendingPhone: phone,
      );
    } on AuthException catch (error) {
      state = state.copyWith(busy: false, error: error.message);
    } catch (_) {
      state = state.copyWith(busy: false, error: 'حصلت مشكلة، جرّب تاني');
    }
  }

  Future<bool> verifyCode(String code) async {
    final verificationId = state.verificationId;
    final phone = state.pendingPhone;
    if (verificationId == null || phone == null) return false;

    state = state.copyWith(busy: true, clearError: true);
    try {
      final user = await ref.read(authServiceProvider).verifyCode(
            verificationId: verificationId,
            code: code,
            phone: phone,
          );
      state = AuthState(status: AuthStatus.signedIn, user: user);
      return true;
    } on AuthException catch (error) {
      state = state.copyWith(busy: false, error: error.message);
      return false;
    } catch (_) {
      state = state.copyWith(busy: false, error: 'الكود مش صح، جرّب تاني');
      return false;
    }
  }

  void switchRole(AppUserRole role) {
    final user = state.user;
    if (user == null) return;
    state = state.copyWith(user: user.copyWith(role: role));
  }

  Future<void> signOut() async {
    await ref.read(authServiceProvider).signOut();
    state = const AuthState(status: AuthStatus.signedOut);
  }

  void clearError() => state = state.copyWith(clearError: true);

  /// ٠١٠١٢٣٤٥٦٧٨ → +٢٠١٠١٢٣٤٥٦٧٨
  static String? normalizePhone(String input) {
    final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 11 && digits.startsWith('01')) {
      return '+20${digits.substring(1)}';
    }
    if (digits.length == 12 && digits.startsWith('201')) {
      return '+$digits';
    }
    return null;
  }
}
