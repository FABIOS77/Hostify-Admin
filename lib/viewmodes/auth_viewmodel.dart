
import 'package:app_vendedor/repositories/auth_repository.dart';
import 'package:flutter/material.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthViewModel with ChangeNotifier {
  final AuthRepository _authRepository;
  AuthStatus _authStatus = AuthStatus.unknown;
  bool _isLoading = false;
  String? _errorMessage;

  AuthStatus get authStatus => _authStatus;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AuthViewModel(this._authRepository) {
    checkLoginStatus();
  }

  Future<void> checkLoginStatus() async {
    final bool loggedIn = await _authRepository.isLoggedIn();
    _authStatus = loggedIn ? AuthStatus.authenticated : AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
  _setLoading(true);
  try {
    await _authRepository.login(email, password);

    _authStatus = AuthStatus.authenticated;
    _errorMessage = null;

    notifyListeners();

  } catch (e) {
    _errorMessage = e.toString().replaceFirst("Exception: ", "");
    _authStatus = AuthStatus.unauthenticated;
  } finally {
    _setLoading(false);
  }
}

  Future<bool> registro({
    required String nombreCompleto,
    required String email,
    required String password,
    required String telefono,
  }) async {
    _setLoading(true);
    try {
      await _authRepository.registro(
        nombreCompleto: nombreCompleto,
        email: email,
        password: password,
        telefono: telefono,
      );
      _errorMessage = null;
      return true;
      
    } catch (e) {
      _errorMessage = e.toString().replaceFirst("Exception: ", "");
      return false;
    } finally {
      _setLoading(false);
    }
  }
  

  Future<void> logout() async {
    await _authRepository.logout();
    _authStatus = AuthStatus.unauthenticated;
    notifyListeners();
  }
  
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}