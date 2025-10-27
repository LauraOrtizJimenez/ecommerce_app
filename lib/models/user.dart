class User {
  final int id;
  final String nombre;
  final String email;
  final int rol;

  User({required this.id, required this.nombre, required this.email, required this.rol});

  factory User.fromJson(Map<String,dynamic> json) => User(
    id: json['id'] ?? 0,
    nombre: json['nombre'] ?? json['Nombre'] ?? '',
    email: json['email'] ?? json['Email'] ?? '',
    rol: json['rol'] ?? json['Rol'] ?? 0
  );
}
