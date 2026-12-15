import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

// Firebase Authentication (email + password)
class AuthState extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  StreamSubscription<User?>? _sub;
  bool loading = true;
  User? _user;

  AuthState() {
    _sub = _auth.authStateChanges().listen((u) {
      _user = u;
      loading = false;
      notifyListeners();
    });
  }

  String? get email => _user?.email;
  String? get uid => _user?.uid;

  // Returns null on success, or an error message.
  Future<String?> register(String emailIn, String password) async {
    if (password.length < 6) return 'Password must be at least 6 characters.';
    try {
      await _auth.createUserWithEmailAndPassword(email: emailIn.trim(), password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return _message(e);
    } catch (_) {
      return 'Something went wrong. Please try again.';
    }
  }

  Future<String?> login(String emailIn, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: emailIn.trim(), password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return _message(e);
    } catch (_) {
      return 'Something went wrong. Please try again.';
    }
  }

  Future<void> logout() => _auth.signOut();

  String _message(FirebaseAuthException e) {
    return switch (e.code) {
      'invalid-email' => 'Please enter a valid email address.',
      'email-already-in-use' => 'This email is already registered. Please log in.',
      'weak-password' => 'Password is too weak (use at least 6 characters).',
      'user-not-found' || 'wrong-password' || 'invalid-credential' || 'invalid-login-credentials' =>
        'Wrong email or password.',
      'user-disabled' => 'This account has been disabled.',
      'too-many-requests' => 'Too many attempts. Please wait a moment and try again.',
      'network-request-failed' => 'No internet connection.',
      'operation-not-allowed' => 'Email/password sign-in is not enabled in the Firebase console.',
      _ => e.message ?? 'Authentication failed (${e.code}).',
    };
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}