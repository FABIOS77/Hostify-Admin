
import 'package:app_vendedor/models/trabajador.dart';
import 'package:app_vendedor/models/foto.dart';

class Edificio {
  int? id;
  String? nombre;
  String? descripcion;
  int? cantPersonas;
  int? cantCamas;
  int? cantBanios;
  int? cantHabitaciones;
  int? tieneWifi;
  int? cantVehiculosParqueo;
  String? precioNoche;
  String? costoLimpieza;
  String? ciudad;
  String? latitud;
  String? longitud;
  int? arrendatarioid;
  DateTime? createdat;
  DateTime? updatedat;
  
  
  Trabajador? trabajador;
  List<Foto>? fotos;

  Edificio({
    this.id,
    this.nombre,
    this.descripcion,
    this.cantPersonas,
    this.cantCamas,
    this.cantBanios,
    this.cantHabitaciones,
    this.tieneWifi,
    this.cantVehiculosParqueo,
    this.precioNoche,
    this.costoLimpieza,
    this.ciudad,
    this.latitud,
    this.longitud,
    this.arrendatarioid,
    this.createdat,
    this.updatedat,
    this.trabajador,
    this.fotos,
  });


  factory Edificio.fromJson(Map<String, dynamic> json) {
    return Edificio(
      id: json['id'],
      nombre: json['nombre'],
      descripcion: json['descripcion'],
      cantPersonas: json['cantPersonas'],
      cantCamas: json['cantCamas'],
      cantBanios: json['cantBanios'],
      cantHabitaciones: json['cantHabitaciones'],
      tieneWifi: json['tieneWifi'],
      cantVehiculosParqueo: json['cantVehiculosParqueo'],
      precioNoche: json['precioNoche'],
      costoLimpieza: json['costoLimpieza'],
      ciudad: json['ciudad'],
      latitud: json['latitud'],
      longitud: json['longitud'],
      arrendatarioid: json['arrendatario_id'],
      
      createdat: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedat: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,

  
      trabajador: json['arrendatario'] != null ? Trabajador.fromJson(json['arrendatario']) : null,

      fotos: json['fotos'] != null
          ? (json['fotos'] as List).map((item) => Foto.fromJson(item)).toList()
          : null,
    );
  }

}