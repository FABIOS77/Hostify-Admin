import 'package:app_vendedor/models/reserva.dart';
import 'package:app_vendedor/services/api_service.dart';

class ReservaRepository {
  final ApiService _apiService;

  ReservaRepository(this._apiService);

  Future<List<Reserva>> getReservasPorLugar(String lugarId) async {
    try {
      final dynamic response = await _apiService.getReservasPorLugar(lugarId);
      print('JSON RECIBIDO DE LA API: $response');
      List<dynamic> rawData;
      if (response is Map<String, dynamic>) {
        
        const String llaveCorrecta = 'reservas';

        if (response.containsKey(llaveCorrecta)) {
          rawData = response[llaveCorrecta] as List<dynamic>;
        } else {
          throw Exception('La API devolvió un Map pero no se encontró la clave "$llaveCorrecta"');
        }
      } else if (response is List<dynamic>) {
        rawData = response;
      } else {
        throw Exception('Respuesta de API inesperada.');
      }

      final List<Reserva> reservas = rawData.map((json) {
        return Reserva.fromJson(json);
      }).toList();
      
      return reservas;

    } catch (e) {
      throw Exception('Error en ReservaRepository: $e');
    }
  }
}