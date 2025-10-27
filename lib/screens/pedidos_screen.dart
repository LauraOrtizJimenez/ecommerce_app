import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/pedido.dart';

class PedidosScreen extends StatefulWidget {
  const PedidosScreen({super.key});
  @override
  State<PedidosScreen> createState() => _PedidosScreenState();
}

class _PedidosScreenState extends State<PedidosScreen> {
  List<Pedido> pedidos = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadPedidos();
  }

  Future<void> loadPedidos() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      error = null;
    });

    try {
      print('Iniciando carga de pedidos...');
      final result = await ApiService.getMisPedidos();
      print('Pedidos recibidos: ${result.length}');
      
      // Imprimir detalles de cada pedido para debug
      for (var pedido in result) {
        print('Pedido:');
        print('  ID: ${pedido.id}');
        print('  Producto: ${pedido.productoNombre}');
        print('  Empresa: ${pedido.empresaNombre}');
        print('  Cantidad: ${pedido.cantidad}');
        print('  Fecha: ${pedido.fechaPedido}');
      }
      
      if (!mounted) return;
      
      setState(() {
        pedidos = result;
        loading = false;
      });

      if (pedidos.isEmpty) {
        print('No se encontraron pedidos');
        setState(() {
          error = 'No tienes pedidos realizados';
        });
      }
    } catch (e, stackTrace) {
      print('Error al cargar pedidos: $e');
      print('Stack trace: $stackTrace');
      if (!mounted) return;
      setState(() {
        error = 'Error al cargar los pedidos: $e';
        loading = false;
      });
    }
  }

  String getEstadoPedido(int estado) {
    switch (estado) {
      case 0:
        return 'Pendiente';
      case 1:
        return 'En proceso';
      case 2:
        return 'Completado';
      case 3:
        return 'Cancelado';
      default:
        return 'Desconocido';
    }
  }

  Color getColorEstado(int estado) {
    switch (estado) {
      case 0:
        return Colors.orange;
      case 1:
        return Colors.blue;
      case 2:
        return Colors.green;
      case 3:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Pedidos', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: loading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Cargando pedidos...'),
                ],
              ),
            )
          : error != null && pedidos.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.shopping_bag_outlined,
                        size: 64,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: loadPedidos,
                        child: const Text('Actualizar'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadPedidos,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: pedidos.length,
                    itemBuilder: (context, index) {
                      final pedido = pedidos[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: ListTile(
                          title: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Pedido #${pedido.id}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Estado: Completado',
                                  style: const TextStyle(color: Colors.green),
                                ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Producto: ${pedido.productoNombre}'),
                              Text('Empresa: ${pedido.empresaNombre}'),
                              Text('Cantidad: ${pedido.cantidad}'),
                              Text('Precio unitario: \$${pedido.precioUnitario.toStringAsFixed(2)}'),
                              Text('Total: \$${pedido.total.toStringAsFixed(2)}'),
                              Text('Fecha: ${pedido.fechaPedido.substring(0, 10)}'),
                            ],
                          ),
                          onTap: () {
                            // TODO: Implementar vista de detalles del pedido
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Detalles del pedido próximamente'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
