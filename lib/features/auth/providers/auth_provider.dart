import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool _isLoggedIn = false;
  String _errorMessage = '';

  bool get isLoggedIn => _isLoggedIn;
  String get errorMessage => _errorMessage;
  String? get userName => _auth.currentUser?.displayName;
  String? get userEmail => _auth.currentUser?.email;

  // Cek status sesi login aktif dari Firebase
  Future<void> checkLoginStatus() async {
    _isLoggedIn = _auth.currentUser != null;
    notifyListeners();
  }

  // Login dengan email dan password
  Future<bool> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      _isLoggedIn = true;
      _errorMessage = '';
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = e.message ?? 'Terjadi kesalahan saat login';
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Gagal melakukan login: $e';
      notifyListeners();
      return false;
    }
  }

  // Register user baru
  Future<bool> register(String email, String password, String name) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      
      // Update displayName
      await _auth.currentUser?.updateDisplayName(name.trim());
      
      _isLoggedIn = true;
      _errorMessage = '';
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = e.message ?? 'Gagal mendaftar';
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Gagal mendaftar: $e';
      notifyListeners();
      return false;
    }
  }

  // Sign out dan hapus data lokal
  Future<void> logout() async {
    await _auth.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    _isLoggedIn = false;
    notifyListeners();
  }
}
