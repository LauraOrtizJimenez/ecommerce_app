import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/producto.dart';
import '../services/api_service.dart';

class EmpresaDashboard extends StatefulWidget {
  const EmpresaDashboard({super.key});

  @override
  State<EmpresaDashboard> createState() => _EmpresaDashboardState();
}

class _EmpresaDashboardState extends State<EmpresaDashboard> {
  List<Producto> productos = [];
  bool loading = true;
  int? empresaId;

  @override
  void initState() {
    super.initState();
    cargarProductos();
  }

  Future<void> cargarProductos() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('userId');
    if (id == null) {
      setState(() => loading = false);
      return;
    }
    empresaId = id;
    final lista = await ApiService.getProductosByEmpresa(empresaId!);
    setState(() {
      productos = lista;
      loading = false;
    });
  }

  void logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) Navigator.pushReplacementNamed(context, '/login');
  }

  void abrirCrearProducto() {
    showDialog(
      context: context,
      builder: (context) {
        final nombreCtrl = TextEditingController();
        final datosCtrl = TextEditingController();
        final precioCtrl = TextEditingController();
        final stockCtrl = TextEditingController();

        return AlertDialog(
          title: const Text('Agregar Producto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nombreCtrl, decoration: const InputDecoration(labelText: 'Nombre')),
                TextField(controller: datosCtrl, decoration: const InputDecoration(labelText: 'Descripción')),
                TextField(controller: precioCtrl, decoration: const InputDecoration(labelText: 'Precio'), keyboardType: TextInputType.number),
                TextField(controller: stockCtrl, decoration: const InputDecoration(labelText: 'Stock'), keyboardType: TextInputType.number),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                if (empresaId == null) return;
                final p = Producto(
                  id: 0,
                  nombre: nombreCtrl.text.trim(),
                  datos: datosCtrl.text.trim(),
                  precio: double.tryParse(precioCtrl.text.trim()) ?? 0.0,
                  stock: int.tryParse(stockCtrl.text.trim()) ?? 0,
                  empresaId: empresaId!,
                  empresa: null,
                );
                final ok = await ApiService.crearProducto(p);
                Navigator.pop(context);
                if (ok) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Producto creado')));
                  cargarProductos();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al crear producto')));
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  void abrirEditarProducto(Producto p) {
    showDialog(
      context: context,
      builder: (context) {
        final nombreCtrl = TextEditingController(text: p.nombre);
        final datosCtrl = TextEditingController(text: p.datos);
        final precioCtrl = TextEditingController(text: p.precio.toString());
        final stockCtrl = TextEditingController(text: p.stock.toString());

        return AlertDialog(
          title: const Text('Editar Producto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nombreCtrl, decoration: const InputDecoration(labelText: 'Nombre')),
                TextField(controller: datosCtrl, decoration: const InputDecoration(labelText: 'Descripción')),
                TextField(controller: precioCtrl, decoration: const InputDecoration(labelText: 'Precio'), keyboardType: TextInputType.number),
                TextField(controller: stockCtrl, decoration: const InputDecoration(labelText: 'Stock'), keyboardType: TextInputType.number),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
              final actualizado = Producto(
               id: p.id,
                nombre: nombreCtrl.text.trim(),
                datos: datosCtrl.text.trim(),
                precio: double.tryParse(precioCtrl.text.trim()) ?? 0.0,
                stock: int.tryParse(stockCtrl.text.trim()) ?? 0,
                empresaId: empresaId!,
                empresa: null,
              );

              final ok = await ApiService.actualizarProducto(actualizado); // ✅ CORREGIDO

            Navigator.pop(context);
            if (ok) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Producto actualizado')),
              );
              cargarProductos();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Error al actualizar producto')),
              );
            }
          },
        child: const Text('Guardar cambios'),
          ),

          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple,
        title: const Text(
          'Empresa Dashboard',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.purple,
        onPressed: abrirCrearProducto,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : productos.isEmpty
              ? const Center(child: Text('No hay productos disponibles.'))
              : ListView.builder(
                  itemCount: productos.length,
                  itemBuilder: (context, index) {
                    final p = productos[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        title: Text(p.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Precio: ${p.precio} Bs\nStock: ${p.stock}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit, color: Colors.purple),
                          onPressed: () => abrirEditarProducto(p),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
