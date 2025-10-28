import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CarritoScreen extends StatefulWidget {
  const CarritoScreen({super.key});

  @override
  State<CarritoScreen> createState() => _CarritoScreenState();
}

class _CarritoScreenState extends State<CarritoScreen> {
  List<Map<String, dynamic>> carrito = [];

  @override
  void initState() {
    super.initState();
    cargarCarrito();
  }

  Future<void> cargarCarrito() async {
    final items = await ApiService.getCart();
    setState(() => carrito = items);
  }

  Future<void> _eliminarProducto(int id) async {
    await ApiService.removeFromCart(id);
    await cargarCarrito();
  }

  Future<void> _confirmarPedido() async {
    final ok = await ApiService.confirmarCarrito();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok
            ? '✅ Pedido confirmado'
            : '⚠️ Error al confirmar el pedido'),
        backgroundColor: ok ? Colors.green : Colors.red,
      ),
    );
    if (ok) cargarCarrito();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Tu carrito 🛒', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: carrito.isEmpty
          ? const Center(
              child: Text('Tu carrito está vacío 😢'),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: carrito.length,
                    itemBuilder: (context, index) {
                      final item = carrito[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            vertical: 6, horizontal: 10),
                        child: ListTile(
                          title: Text(item['nombre']),
                          subtitle: Text(
                              'Cantidad: ${item['cantidad']}  |  \$${item['precio']} c/u'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.red),
                            onPressed: () => _eliminarProducto(item['id']),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      minimumSize: const Size.fromHeight(50),
                    ),
                    icon: const Icon(Icons.check),
                    label: const Text('Confirmar pedido'),
                    onPressed: _confirmarPedido,
                  ),
                ),
              ],
            ),
    );
  }
}
