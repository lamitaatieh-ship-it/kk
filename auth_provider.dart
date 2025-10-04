// ✅ Firebase Auth package to manage login, register, etc.
import 'package:firebase_auth/firebase_auth.dart';

// 🧠 For using ChangeNotifier (state management)
import 'package:flutter/foundation.dart';

// ✅ This is a custom service where actual Firebase code exists
import '../services/auth_service.dart';

// ✅ This provider manages all user authentication logic
class AuthProvider with ChangeNotifier {
  // 🔧 Create an instance of AuthService (where the real Firebase code is)
  final _authService = AuthService();

  // 🧍 Store the currently logged-in user (nullable)
  User? _user;

  // 🔄 To track if we're loading (e.g., during login/register)
  bool _isLoading = false;

  // ✅ Constructor: runs when this class is created
  AuthProvider() {
    // 🧍 Set the current user from Firebase Auth
    _user = _authService.currentUser;

    // 👂 Listen to Firebase auth state changes (login/logout)
    _authService.authStateChanges.listen((User? user) {
      _user = user;          // Update local user
      notifyListeners();     // Tell the app to rebuild any UI listening to this
    });
  }

  // 🔓 Getters
  User? get user => _user;          // Get current user info
  bool get isAuth => _user != null; // Returns true if user is logged in
  bool get isLoading => _isLoading; // Returns true if we're in loading state

  // ✅ Login with email & password
  Future<void> signIn({required String email, required String password}) async {
    try {
      _isLoading = true;
      notifyListeners(); // Tell the UI to show a loading spinner

      await _authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } finally {
      _isLoading = false;
      notifyListeners(); // Stop the loading spinner
    }
  }

  // ✅ Register with email, password, and name (optionally address)
  Future<void> register({
    required String name,
    required String email,
    required String password,
    String shippingAddress = '',
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _authService.registerWithEmailAndPassword(
        name: name,
        email: email,
        password: password,
        shippingAddress: shippingAddress,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ Sign in using Google account
  Future<void> signInWithGoogle() async {
    try {
      _isLoading = true;
      notifyListeners();

      await _authService.signInWithGoogle();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ Sign out (logout)
  Future<void> signOut() async {
    try {
      _isLoading = true;
      notifyListeners();

      await _authService.signOut();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ Reset password (send reset email)
  Future<void> resetPassword(String email) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _authService.resetPassword(email);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
