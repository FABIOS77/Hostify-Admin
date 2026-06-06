class Trabajador {
  int? id;
  String? nombreCompleto;
  String? email;
  String? telefono;
  

  Trabajador({
    this.id,
    this.nombreCompleto,
    this.email,
    this.telefono,
  });

  factory Trabajador.fromJson(Map<String, dynamic> json) {
    return Trabajador(
      id: json['id'],
      nombreCompleto: json['nombrecompleto'],
      email: json['email'],
      telefono: json['telefono'],
    );
  }
}