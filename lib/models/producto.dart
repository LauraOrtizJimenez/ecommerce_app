class Producto {
  final int id;
  final String nombre;
  final String datos;
  final double precio;
  int stock;
  final int empresaId;
  final String? empresa; // nombre de la empresa (puede venir del backend)

  Producto({
    required this.id,
    required this.nombre,
    required this.datos,
    required this.precio,
    required this.stock,
    required this.empresaId,
    this.empresa,
  });

  factory Producto.fromJson(Map<String, dynamic> json) => Producto(
        id: json['id'] ?? 0,
        nombre: json['nombre'] ?? '',
        datos: json['datos'] ?? '',
        precio: (json['precio'] is int)
            ? (json['precio'] as int).toDouble()
            : (json['precio'] ?? 0.0),
        stock: json['stock'] ?? 0,
        empresaId: json['empresaId'] ?? json['EmpresaId'] ?? 0,
        empresa: json['empresa'] ?? json['Empresa'] ?? null,
      );

  Map<String, dynamic> toJsonCreate() => {
        'id': id,
        'nombre': nombre,
        'datos': datos,
        'precio': precio,
        'stock': stock,
        'empresaId': empresaId,
        'empresa': empresa,
      };
}

