import 'package:app_vendedor/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRepository {
  final ApiService _apiService;

  AuthRepository(this._apiService);

  static const String _userIdKey = 'user_id';

  Future<void> login(String email, String password) async {
    try {
      final response = await _apiService.loginArrendatario(email, password);
      if (response.containsKey('id')) {
        final userId = response['id'].toString(); 
        await _saveUserId(userId);
        
      } else {
        throw Exception('Respuesta de API no contiene ID de usuario');
      }
    } catch (e) {
      throw Exception('Error en AuthRepository (Login): $e');
    }
  }

  Future<void> registro({
    required String nombreCompleto,
    required String email,
    required String password,
    required String telefono,
  }) async {
    try {
      await _apiService.registroArrendatario(
        nombreCompleto: nombreCompleto,
        email: email,
        password: password,
        telefono: telefono,
      );
    } catch (e) {
      throw Exception('Error en AuthRepository (Registro): $e');
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_userIdKey);
  }
  Future<void> _saveUserId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userIdKey, userId);
  }

  Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userIdKey);
  }
}