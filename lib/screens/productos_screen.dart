import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/producto.dart';

class ProductosScreen extends StatefulWidget {
  final int empresaId;
  final String empresaNombre;

  const ProductosScreen({
    super.key,
    required this.empresaId,
    required this.empresaNombre,
  });

  @override
  State<ProductosScreen> createState() => _ProductosScreenState();
}

class _ProductosScreenState extends State<ProductosScreen> {
  List<Producto> productos = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    fetchProductos();
  }

  Future<void> fetchProductos() async {
    try {
      final result = await ApiService.getProductosByEmpresa(widget.empresaId, empresaNombre: widget.empresaNombre);
      if (mounted) {
        setState(() {
          productos = result;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error al cargar productos: $e');
      if (mounted) {
        setState(() {
          _error = 'Error al cargar productos: $e';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _hacerPedido(Producto producto) async {
    // Mostrar diálogo para seleccionar cantidad
    final int? cantidad = await showDialog<int>(
      context: context,
      builder: (BuildContext context) {
        int selectedCantidad = 1;
        return AlertDialog(
          title: Text('Pedido de ${producto.nombre}'),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Selecciona la cantidad:'),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: selectedCantidad > 1
                            ? () => setState(() => selectedCantidad--)
                            : null,
                      ),
                      Text(
                        '$selectedCantidad',
                        style: const TextStyle(fontSize: 20),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: selectedCantidad < producto.stock
                            ? () => setState(() => selectedCantidad++)
                            : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Total: \$${(producto.precio * selectedCantidad).toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
              child: const Text('Confirmar'),
              onPressed: () => Navigator.of(context).pop(selectedCantidad),
            ),
          ],
        );
      },
    );

    if (cantidad != null) {
      try {
        print('Haciendo pedido con:');
        print('Precio unitario: ${producto.precio}');
        print('Cantidad: $cantidad');
        print('Total esperado: ${producto.precio * cantidad}');
        
        final success = await ApiService.crearPedido(
          widget.empresaNombre,
          producto.id,
          cantidad,
          producto.precio  // Pasamos el precio unitario
        );

        if (mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Pedido realizado con éxito'),
                backgroundColor: Colors.green,
              ),
            );
            // Actualizar el stock local
            setState(() {
              producto.stock -= cantidad;
            });
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Error al realizar el pedido'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Productos de ${widget.empresaNombre}', 
          style: const TextStyle(color: Colors.white)
        ),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(_error!, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _isLoading = true;
                            _error = null;
                          });
                          fetchProductos();
                        },
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : productos.isEmpty
                  ? const Center(
                      child: Text('No hay productos disponibles'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: productos.length,
                      itemBuilder: (context, index) {
                        final producto = productos[index];
                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
                          child: ListTile(
                            onTap: producto.stock > 0
                                ? () => _hacerPedido(producto)
                                : null,
                            title: Text(
                              producto.nombre,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(producto.datos),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '\$${producto.precio.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: producto.stock > 0 
                                          ? Colors.green.shade100 
                                          : Colors.red.shade100,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        producto.stock > 0
                                            ? 'Stock: ${producto.stock}'
                                            : 'AGOTADO',
                                        style: TextStyle(
                                          color: producto.stock > 0 
                                            ? Colors.green.shade800 
                                            : Colors.red.shade800,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                              color: Colors.deepPurple,
                              borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.shopping_bag_outlined,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}

