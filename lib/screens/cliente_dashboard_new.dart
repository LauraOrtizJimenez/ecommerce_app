import 'package:flutter/material.dart';
import 'dart:convert';
import 'productos_screen.dart';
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
      print('Iniciando fetchEmpresas...');
      final empresasResult = await ApiService.getCompanies();
      print('Empresas obtenidas: $empresasResult');

      if (!mounted) return;

      setState(() {
        empresas = empresasResult;
        _isLoading = false;
        _error = null;
      });

      if (empresasResult.isEmpty) {
        print('No se encontraron empresas en la respuesta');
        setState(() {
          _error = 'No se encontraron empresas registradas';
        });
      }
    } catch (e) {
      print('Error al cargar empresas: $e');
      
      if (!mounted) return;
      
      setState(() {
        _error = 'Error al cargar empresas: $e';
        _isLoading = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al cargar las empresas: $e'),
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
        title: const Text('Empresas Disponibles'),
        backgroundColor: Colors.deepPurple,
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
                                  style: const TextStyle(color: Colors.white),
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