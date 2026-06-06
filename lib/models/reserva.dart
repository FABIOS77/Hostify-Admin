import 'package:app_vendedor/models/cliente.dart';

class Reserva {
  int? id;
  String? fechaLlegada;
  String? fechaSalida;
  double? montoTotal;
  Cliente? cliente;

  Reserva({
    this.id,
    this.fechaLlegada,
    this.fechaSalida,
    this.montoTotal,
    this.cliente,
  });

  factory Reserva.fromJson(Map<String, dynamic> json) {
    return Reserva(
      id: int.tryParse(json['id'].toString()) ??
          (json['id'] is int ? json['id'] : null),
      
      fechaLlegada: json['fechaInicio'],
      fechaSalida: json['fechaFin'],
      
      montoTotal: double.tryParse(json['precioTotal'].toString()) ??
          (json['precioTotal'] is num ? json['precioTotal'].toDouble() : null),
      
      cliente: json['cliente'] != null ? Cliente.fromJson(json['cliente']) : null,
    );
  }
}