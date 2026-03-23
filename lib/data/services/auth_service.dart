import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';

class AuthService {
  FirebaseAuth? _auth;
  final SharedPreferences _prefs;

  AuthService(this._prefs) {
    try {
      _auth = FirebaseAuth.instance;
    } catch (e) {
      debugPrint('FirebaseAuth not available: $e');
    }
  }

  User? get currentUser => _auth?.currentUser;

  Stream<User?> get authStateChanges =>
      _auth?.authStateChanges() ?? Stream.value(null);

  Future<UserCredential?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    if (_auth == null) {
      throw Exception('Authentication is not available offline.');
    }
    try {
      return await _auth!.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<UserCredential?> createUserWithEmailAndPassword(
    String email,
    String password,
  ) async {
    if (_auth == null) {
      throw Exception('Authentication is not available offline.');
    }
    try {
      return await _auth!.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> signOut() async {
    await _auth?.signOut();
  }

  Future<void> sendPasswordResetEmail(String email) async {
    if (_auth == null) {
      throw Exception('Authentication is not available offline.');
    }
    try {
      await _auth!.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<bool> isPremium() async {
    return _prefs.getBool(AppConstants.isPremiumKey) ?? false;
  }

  Future<void> setPremium(bool isPremium) async {
    await _prefs.setBool(AppConstants.isPremiumKey, isPremium);
  }

  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'invalid-email':
        return 'The email address is invalid.';
      default:
        return 'An error occurred: ${e.message}';
    }
  }
}
