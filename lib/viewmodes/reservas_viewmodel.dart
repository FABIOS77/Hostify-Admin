import 'package:app_vendedor/models/reserva.dart';
import 'package:app_vendedor/repositories/reserva_repository.dart';
import 'package:flutter/material.dart';

class ReservasViewModel with ChangeNotifier {
  final ReservaRepository _reservaRepository;

  bool _isLoading = false;
  List<Reserva> _reservas = [];
  String? _errorMessage;

  bool get isLoading => _isLoading;
  List<Reserva> get reservas => _reservas;
  String? get errorMessage => _errorMessage;

  ReservasViewModel(this._reservaRepository);

  Future<void> fetchReservas(String lugarId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _reservas = await _reservaRepository.getReservasPorLugar(lugarId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
}