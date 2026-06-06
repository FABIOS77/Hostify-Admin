
import 'dart:io';
import 'package:app_vendedor/models/edificio.dart';
import 'package:app_vendedor/services/api_service.dart';

class PlaceRepository {
  final ApiService _apiService;
  PlaceRepository(this._apiService);

  Future<void> crearNuevoLugar(
    Map<String, dynamic> lugarData,
    List<File> fotos,
  ) async {
    try {
      final nuevoLugar = await _apiService.createLugar(lugarData);
      if (!nuevoLugar.containsKey('id')) {
        throw Exception('La API no devolvió un ID para el nuevo lugar');
      }
      final String lugarId = nuevoLugar['id'].toString();

      for (var foto in fotos) {
        await _apiService.uploadLugarFoto(lugarId, foto);
      }
      
    } catch (e) {
      throw Exception('Error en LugarRepository: $e');
    }
  }
  Future<List<Edificio>> getMisLugares(String arrendatarioId) async {
    try {
      final List<dynamic> jsonList = await _apiService.getLugaresPorArrendatario(arrendatarioId);
      print(jsonList);
      final List<Edificio> edificios = jsonList
          .map((json) => Edificio.fromJson(json as Map<String, dynamic>))
          .toList();
      return edificios;

    } catch (e) {
      throw Exception('Error en PlaceRepository (getMisLugares): $e');
    }
  }
}