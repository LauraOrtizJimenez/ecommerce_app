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

  List<Producto> carrito = [];
  List<Map<String, dynamic>> misPedidos = []; // 🧾 lista local de pedidos

  @override
  void initState() {
    super.initState();
    fetchProductos();
  }

  Future<void> fetchProductos() async {
    try {
      final result = await ApiService.getProductosByEmpresa(
        widget.empresaId,
        empresaNombre: widget.empresaNombre,
      );
      if (mounted) {
        setState(() {
          productos = result;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error al cargar productos: $e';
          _isLoading = false;
        });
      }
    }
  }

  void _agregarAlCarrito(Producto producto) {
    if (producto.stock <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Este producto está agotado 😢'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      final index = carrito.indexWhere((p) => p.id == producto.id);
      if (index != -1) {
        if (carrito[index].cantidad < producto.stock) {
          carrito[index].cantidad++;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No puedes agregar más, alcanzaste el stock máximo'),
              backgroundColor: Colors.orangeAccent,
            ),
          );
        }
      } else {
        carrito.add(producto.copyWith(cantidad: 1));
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${producto.nombre} añadido al carrito'),
        backgroundColor: Colors.deepPurple,
      ),
    );
  }

  void _verCarrito() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateModal) {
          double total = 0;
          for (var p in carrito) {
            total += p.precio * p.cantidad;
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: carrito.isEmpty
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 20),
                      const Icon(Icons.remove_shopping_cart,
                          size: 60, color: Colors.deepPurple),
                      const SizedBox(height: 16),
                      const Text(
                        'Tu carrito está vacío 🛒',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.deepPurple),
                      ),
                      const SizedBox(height: 24),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.close, color: Colors.deepPurple),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.deepPurple),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        label: const Text(
                          'Cerrar',
                          style: TextStyle(color: Colors.deepPurple),
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        '🛍 Tu Carrito',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                      const Divider(),
                      Flexible(
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: carrito.length,
                          itemBuilder: (context, i) {
                            final p = carrito[i];
                            return ListTile(
                              title: Text(p.nombre),
                              subtitle: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                            Icons.remove_circle_outline,
                                            color: Colors.deepPurple),
                                        onPressed: p.cantidad > 1
                                            ? () => setStateModal(() {
                                                  p.cantidad--;
                                                })
                                            : null,
                                      ),
                                      Text('${p.cantidad}',
                                          style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold)),
                                      IconButton(
                                        icon: const Icon(
                                            Icons.add_circle_outline,
                                            color: Colors.deepPurple),
                                        onPressed: p.cantidad < p.stock
                                            ? () => setStateModal(() {
                                                  p.cantidad++;
                                                })
                                            : null,
                                      ),
                                    ],
                                  ),
                                  Text(
                                    '\$${(p.precio * p.cantidad).toStringAsFixed(2)}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87),
                                  ),
                                ],
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.deepPurple),
                                onPressed: () {
                                  setState(() {
                                    carrito.remove(p);
                                  });
                                  Navigator.pop(context);
                                  _verCarrito();
                                },
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Total: \$${total.toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton.icon(
                            icon: const Icon(Icons.check, color: Colors.white),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepPurple,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            label: const Text('Finalizar Pedido'),
                            onPressed: () {
                              // 🧾 Guardar pedido en la lista local
                              setState(() {
                                for (var p in carrito) {
                                  misPedidos.add({
                                    'nombre': p.nombre,
                                    'cantidad': p.cantidad,
                                    'precio': p.precio,
                                    'total': p.precio * p.cantidad,
                                  });
                                }
                                carrito.clear();
                              });

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Pedido completado (modo demostración)'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                              Navigator.pop(context);
                            },
                          ),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.cancel_outlined,
                                color: Colors.deepPurple),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.deepPurple),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            label: const Text(
                              'Cerrar',
                              style: TextStyle(color: Colors.deepPurple),
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.delete_sweep_outlined,
                                color: Colors.deepPurple),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.deepPurple),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            label: const Text(
                              'Eliminar todo',
                              style: TextStyle(color: Colors.deepPurple),
                            ),
                            onPressed: () {
                              setState(() {
                                carrito.clear();
                              });
                              Navigator.pop(context);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }

  void _verMisPedidos() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: misPedidos.isEmpty
              ? const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: 20),
                    Icon(Icons.history, size: 60, color: Colors.deepPurple),
                    SizedBox(height: 16),
                    Text(
                      'Aún no has hecho pedidos 🛍️',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.deepPurple),
                    ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      '🧾 Mis Pedidos',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                    const Divider(),
                    ...misPedidos.map((pedido) => ListTile(
                          title: Text(pedido['nombre']),
                          subtitle: Text('Cantidad: ${pedido['cantidad']}'),
                          trailing: Text(
                            '\$${pedido['total'].toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black87),
                          ),
                        )),
                  ],
                ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Productos de ${widget.empresaNombre}',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.list_alt_outlined, color: Colors.white),
            onPressed: _verMisPedidos,
          ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined,
                    color: Colors.white),
                onPressed: _verCarrito,
              ),
              if (carrito.isNotEmpty)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      carrito.length.toString(),
                      style: const TextStyle(
                        color: Colors.deepPurple,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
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
                          margin: const EdgeInsets.symmetric(
                              vertical: 4, horizontal: 0),
                          child: ListTile(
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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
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
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: producto.stock > 0
                                            ? Colors.green.shade100
                                            : Colors.red.shade100,
                                        borderRadius:
                                            BorderRadius.circular(12),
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
                            trailing: Container(
                              decoration: BoxDecoration(
                                color: Colors.deepPurple,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.5,
                                ),
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.add_shopping_cart,
                                    color: Colors.white),
                                onPressed: () => _agregarAlCarrito(producto),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}

