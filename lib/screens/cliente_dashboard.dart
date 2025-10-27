import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'productos_screen.dart';
import 'pedidos_screen.dart';
import '../services/api_service.dart';
import '../models/user.dart';

class ClienteDashboard extends StatefulWidget {
  const ClienteDashboard({super.key});

  @override
  State<ClienteDashboard> createState() => _ClienteDashboardState();
}

class _ClienteDashboardState extends State<ClienteDashboard> {
  List<User> empresas = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    fetchEmpresas();
  }

  Future<void> fetchEmpresas() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Verificar token primero
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      print('Token actual para Dashboard: $token');

      if (token == null) {
        print('No hay token, redirigiendo a login');
        Navigator.pushReplacementNamed(context, '/login');
        return;
      }

      print('Iniciando fetchEmpresas...');
      final empresasResult = await ApiService.getCompanies();
      print('Empresas obtenidas: $empresasResult');
      print('Número de empresas: ${empresasResult.length}');

      if (!mounted) return;

      if (empresasResult.isEmpty) {
        print('No se encontraron empresas en la respuesta');
        // Intentar recargar automáticamente una vez
        await Future.delayed(const Duration(seconds: 1));
        final segundoIntento = await ApiService.getCompanies();
        
        if (segundoIntento.isNotEmpty) {
          if (!mounted) return;
          setState(() {
            empresas = segundoIntento;
            _isLoading = false;
            _error = null;
          });
          return;
        }
        
        setState(() {
          _error = 'No se encontraron empresas registradas.\nPor favor, contacta al administrador.';
          _isLoading = false;
        });
        
        // Mostrar detalles en un SnackBar
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No hay empresas registradas en el sistema. Intente cerrar sesión y volver a iniciar.'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 5),
            action: null,
          ),
        );
      } else {
        setState(() {
          empresas = empresasResult;
          _isLoading = false;
          _error = null;
        });
      }
    } catch (e, stackTrace) {
      print('Error al cargar empresas: $e');
      print('Stack trace: $stackTrace');
      
      if (!mounted) return;
      
      setState(() {
        _error = 'Error al cargar empresas. Por favor, intente nuevamente.';
        _isLoading = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Error al cargar las empresas: $e\nIntente cerrar sesión y volver a iniciar.'),
              ),
            ],
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Empresas Disponibles', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // Botón para ver pedidos
          IconButton(
            icon: const Icon(Icons.shopping_bag),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PedidosScreen(),
                ),
              );
            },
            tooltip: 'Ver mis pedidos',
          ),
          // Botón para cerrar sesión
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              if (mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Cargando empresas...'),
                ],
              ),
            )
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: fetchEmpresas,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : empresas.isEmpty
                  ? const Center(
                      child: Text('No hay empresas disponibles'),
                    )
                  : RefreshIndicator(
                      onRefresh: fetchEmpresas,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: empresas.length,
                        itemBuilder: (context, index) {
                          final empresa = empresas[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.deepPurple,
                                child: Text(
                                  empresa.nombre.substring(0, 1).toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(
                                empresa.nombre,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    empresa.email,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Empresa registrada',
                                    style: TextStyle(
                                      color: Colors.green[700],
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: const Icon(Icons.arrow_forward_ios),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ProductosScreen(
                                      empresaId: empresa.id,
                                      empresaNombre: empresa.nombre,
                                    ),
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