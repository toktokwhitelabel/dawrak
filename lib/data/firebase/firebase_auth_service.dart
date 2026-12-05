import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';

/// تسجيل دخول برقم الموبايل عن طريق Firebase Auth، وبيانات المستخدم في Firestore.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  AppUser? _cached;

  @override
  AppUser? get currentUser => _cached;

  @override
  Stream<AppUser?> get userChanges =>
      _auth.authStateChanges().asyncMap(_loadUser);

  @override
  Future<String> requestCode(String phone) async {
    final completer = Completer<String>();
    await _auth.verifyPhoneNumber(
      phoneNumber: phone,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (credential) async {
        await _auth.signInWithCredential(credential);
        if (!completer.isCompleted) completer.complete('');
      },
      verificationFailed: (error) {
        if (!completer.isCompleted) {
          completer.completeError(
            AuthException(error.message ?? 'مش قادرين نبعت الكود دلوقتي'),
          );
        }
      },
      codeSent: (verificationId, resendToken) {
        if (!completer.isCompleted) completer.complete(verificationId);
      },
      codeAutoRetrievalTimeout: (verificationId) {
        if (!completer.isCompleted) completer.complete(verificationId);
      },
    );
    return completer.future;
  }

  @override
  Future<AppUser> verifyCode({
    required String verificationId,
    required String code,
    required String phone,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: code,
    );
    final result = await _auth.signInWithCredential(credential);
    final user = await _loadUser(result.user);
    if (user == null) {
      throw const AuthException('الدخول مشي، جرّب تاني');
    }
    return user;
  }

  @override
  Future<void> signOut() async {
    _cached = null;
    await _auth.signOut();
  }

  Future<AppUser?> _loadUser(User? firebaseUser) async {
    if (firebaseUser == null) {
      _cached = null;
      return null;
    }
    final ref = _db.collection('users').doc(firebaseUser.uid);
    final snapshot = await ref.get();
    final data = snapshot.data();
    if (data == null) {
      final created = AppUser(
        id: firebaseUser.uid,
        name: 'عميل جديد',
        phone: firebaseUser.phoneNumber ?? '',
      );
      await ref.set(created.toJson());
      _cached = created;
      return created;
    }
    final user = AppUser.fromJson(snapshot.id, data);
    _cached = user;
    return user;
  }
}
