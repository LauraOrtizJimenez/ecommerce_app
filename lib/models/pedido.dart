class Pedido {
  final int id;
  final String productoNombre;
  final String empresaNombre;
  final int cantidad;
  final String fechaPedido;
  final double precioUnitario;
  final double total;

  Pedido({
    required this.id,
    required this.productoNombre,
    required this.empresaNombre,
    required this.cantidad,
    required this.fechaPedido,
    required this.precioUnitario,
    required this.total,
  });

  factory Pedido.fromJson(Map<String, dynamic> json) => Pedido(
        id: json['id'] ?? json['Id'] ?? 0,
        productoNombre: json['productoNombre'] ?? json['ProductoNombre'] ?? '',
        empresaNombre: json['empresaNombre'] ?? json['EmpresaNombre'] ?? '',
        cantidad: json['cantidad'] ?? json['Cantidad'] ?? 0,
        fechaPedido: json['fechaPedido'] ?? json['FechaPedido'] ?? '',
        precioUnitario:
            (json['precioUnitario'] ?? json['PrecioUnitario'] ?? 0).toDouble(),
        total: (json['total'] ?? json['Total'] ?? 0).toDouble(),
      );
}

