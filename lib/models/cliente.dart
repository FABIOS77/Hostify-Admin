class Cliente {
  int? id;
  String? nombreCompleto;
  String? email;
  String? telefono;

  Cliente({
    this.id,
    this.nombreCompleto,
    this.email,
    this.telefono,
  });

  factory Cliente.fromJson(Map<String, dynamic> json) {
    return Cliente(
      id: json['id'],
      nombreCompleto: json['nombrecompleto'],
      email: json['email'],
      telefono: json['telefono'],
    );
  }
}