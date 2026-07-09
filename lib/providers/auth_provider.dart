import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../services/firestore_service.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth? _auth;
  final FirestoreService _firestoreService;

  User? _user;
  bool _isAdmin = false;
  bool _isLoading = false;

  User? get user => _user;
  bool get isAdmin => _isAdmin;
  bool get isLoading => _isLoading;

  AuthProvider({FirebaseAuth? auth, FirestoreService? firestoreService})
      : _auth = auth ?? (Firebase.apps.isNotEmpty ? FirebaseAuth.instance : null),
        _firestoreService = firestoreService ?? FirestoreService() {
    // Listen for auth state changes to update local user state if Firebase is initialized
    if (_auth != null && Firebase.apps.isNotEmpty) {
      _auth!.authStateChanges().listen((User? user) async {
        _user = user;
        if (user != null) {
          _isLoading = true;
          notifyListeners();
          _isAdmin = await _firestoreService.checkIfAdmin(user.uid);
        } else {
          _isAdmin = false;
        }
        _isLoading = false;
        notifyListeners();
      });
    }
  }

  /// Sign in with email and password, verifying they are configured as an admin in Firestore
  Future<String?> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    if (Firebase.apps.isEmpty || _auth == null) {
      // In demo mode, simulate successful admin login immediately
      _isAdmin = true;
      _isLoading = false;
      notifyListeners();
      return null;
    }

    try {
      final credential = await _auth!.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      final uid = credential.user?.uid;
      if (uid != null) {
        _isAdmin = await _firestoreService.checkIfAdmin(uid);
        if (!_isAdmin) {
          // Immediately log out if verified not to be an admin
          await _auth!.signOut();
          _isLoading = false;
          notifyListeners();
          return "Access Denied: You are not registered as an administrator.";
        }
      }
      
      _isLoading = false;
      notifyListeners();
      return null; // Success
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.message ?? "Authentication failed.";
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.toString();
    }
  }

  /// Sign out the current user and reset admin authorization state
  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();
    if (Firebase.apps.isNotEmpty && _auth != null) {
      await _auth!.signOut();
    }
    _isAdmin = false;
    _isLoading = false;
    notifyListeners();
  }
}
