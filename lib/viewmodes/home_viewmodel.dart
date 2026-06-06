import 'package:app_vendedor/models/edificio.dart';
import 'package:app_vendedor/repositories/auth_repository.dart';
import 'package:app_vendedor/repositories/place_repository.dart';

import 'package:flutter/material.dart';

class HomeViewModel with ChangeNotifier {
  final AuthRepository _authRepository;
  final PlaceRepository _placeRepository;

  bool _isLoading = false;
  List<Edificio> _lugares = [];
  String? _errorMessage;

  bool get isLoading => _isLoading;
  List<Edificio> get lugares => _lugares;
  String? get errorMessage => _errorMessage;

  HomeViewModel(this._authRepository, this._placeRepository) {
    fetchMisLugares();
  }

  Future<void> fetchMisLugares() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {

      final String? userId = await _authRepository.getUserId();
      if (userId == null) {
        throw Exception('Usuario no autenticado.');
      }
      _lugares = await _placeRepository.getMisLugares(userId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}