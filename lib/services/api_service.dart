import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class ApiService {

  final String _baseUrl = "https://airbnbmob2.site/api";

  final Map<String, String> _headers = {
    'Content-Type': 'application/json; charset=UTF-8',
    'Accept': 'application/json',
  };

  Future<Map<String, dynamic>> loginArrendatario(String email, String password) async {
    final url = Uri.parse('$_baseUrl/arrendatario/login');
    
    final body = jsonEncode({
      'email': email,
      'password': password,
    });

    final response = await http.post(url, headers: _headers, body: body);

    if (response.statusCode == 200) {
      print('Respuesta del Login: ${response.body}');
      return jsonDecode(response.body);
    } else {
      throw Exception('Error en el login: ${response.body}');
    }
  }
  Future<Map<String, dynamic>> registroArrendatario({
    required String nombreCompleto,
    required String email,
    required String password,
    required String telefono,
  }) async {
    final url = Uri.parse('$_baseUrl/arrendatario/registro');
    
    final body = jsonEncode({
      'nombrecompleto': nombreCompleto,
      'email': email,
      'password': password,
      'telefono': telefono,
    });

    final response = await http.post(url, headers: _headers, body: body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error en el registro: ${response.body}');
    }
  }
  Future<Map<String, dynamic>> createLugar(Map<String, dynamic> lugarData) async {
    
    final body = jsonEncode(lugarData);
    http.Response response;
    if (lugarData.containsKey('id')) {
      final String id = lugarData['id'].toString();
      
      final urlUpdate = Uri.parse('$_baseUrl/lugares/$id'); 
      response = await http.put(urlUpdate, headers: _headers, body: body);
      
    } else {
      final urlCreate = Uri.parse('$_baseUrl/lugares');
      response = await http.post(urlCreate, headers: _headers, body: body);
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      print('Operación exitosa: ${response.body}');
      return jsonDecode(response.body);
    } else {
      print('Error en API (${response.statusCode}): ${response.body}');
      throw Exception('Error al guardar el lugar: ${response.body}');
    }
  }
  Future<void> uploadLugarFoto(String lugarId, File imageFile) async {
    final url = Uri.parse('$_baseUrl/lugares/$lugarId/foto');

    final request = http.MultipartRequest('POST', url);
    
    request.files.add(
      await http.MultipartFile.fromPath(
        'foto',
        imageFile.path,
        contentType: MediaType('image', 'jpeg'),
      ),
    );
    
    request.headers['Accept'] = 'application/json';

    final response = await request.send();

    if (response.statusCode != 200 && response.statusCode != 201) {
      final responseBody = await response.stream.bytesToString();
      throw Exception('Error al subir la foto: $responseBody');
    }
  }

  Future<List<dynamic>> getLugaresPorArrendatario(String arrendatarioId) async {
    final url = Uri.parse('$_baseUrl/lugares/arrendatario/$arrendatarioId');
    
    final response = await http.get(url, headers: _headers);
    if (response.statusCode == 200) {
      return jsonDecode(response.body); 
    } else {
      throw Exception('Error al obtener lugares: ${response.body}');
    }
  }

  
  Future<dynamic> getReservasPorLugar(String lugarId) async {
    final url = Uri.parse('$_baseUrl/reservas/lugar/$lugarId');
    
    final response = await http.get(url, headers: _headers);

    if (response.statusCode == 200) {

      return jsonDecode(response.body); 
    } else {
      throw Exception('Error al obtener las reservas: ${response.body}');
    }
  }


}

