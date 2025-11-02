import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  UserModel? _currentUser;
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  Future<void> loadCurrentUser() async {
    String? uid = _authService.currentUser?.uid;
    if (uid != null) {
      _currentUser = await _authService.getUserData(uid);
      notifyListeners();
    }
  }

  Future<String?> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    _isLoading = true;
    notifyListeners();

    String? error = await _authService.signUp(
      email: email,
      password: password,
      displayName: displayName,
    );

    if (error == null) {
      await loadCurrentUser();
    }

    _isLoading = false;
    notifyListeners();
    return error;
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    String? error = await _authService.signIn(
      email: email,
      password: password,
    );

    if (error == null) {
      await loadCurrentUser();
    }

    _isLoading = false;
    notifyListeners();
    return error;
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _currentUser = null;
    notifyListeners();
  }

  Future<void> updateProfile({
    String? displayName,
    String? bio,
    String? photoUrl,
  }) async {
    if (_currentUser != null) {
      await _authService.updateUserProfile(
        uid: _currentUser!.uid,
        displayName: displayName,
        bio: bio,
        photoUrl: photoUrl,
      );
      await loadCurrentUser();
    }
  }
}
