class Producto {
  final int id;
  final String nombre;
  final String datos;
  final double precio;
  int stock;
  final int empresaId;
  final String? empresa; // nombre de la empresa (puede venir del backend)
  int cantidad; // 👉 nueva propiedad para manejar cantidad en carrito

  Producto({
    required this.id,
    required this.nombre,
    required this.datos,
    required this.precio,
    required this.stock,
    required this.empresaId,
    this.empresa,
    this.cantidad = 1, // valor por defecto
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
        cantidad: json['cantidad'] ?? 1,
      );

  Map<String, dynamic> toJsonCreate() => {
        'id': id,
        'nombre': nombre,
        'datos': datos,
        'precio': precio,
        'stock': stock,
        'empresaId': empresaId,
        'empresa': empresa,
        'cantidad': cantidad,
      };

  // 👉 nuevo método para copiar producto con cambios (como cantidad)
  Producto copyWith({
    int? id,
    String? nombre,
    String? datos,
    double? precio,
    int? stock,
    int? empresaId,
    String? empresa,
    int? cantidad,
  }) {
    return Producto(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      datos: datos ?? this.datos,
      precio: precio ?? this.precio,
      stock: stock ?? this.stock,
      empresaId: empresaId ?? this.empresaId,
      empresa: empresa ?? this.empresa,
      cantidad: cantidad ?? this.cantidad,
    );
  }
}

