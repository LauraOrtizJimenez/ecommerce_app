import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  Map<String, dynamic>? adminData;

  @override
  void initState() {
    super.initState();
    cargarDatosAdmin();
  }

    Future<void> cargarDatosAdmin() async {
    final data = await ApiService.getUserInfo();

    if (data != null) {
      setState(() {
        adminData = {
          'nombre': data['nombre'] ?? 'Admin',
          'email': data['email'] ?? 'admin@email.com',
        };
      });
    } else {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        adminData = {
          'nombre': prefs.getString('nombre') ?? 'Admin',
          'email': prefs.getString('email') ?? 'admin@email.com',
        };
      });
    }
  }


  void logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  void mostrarDatosAdmin() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Datos del Administrador'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nombre: ${adminData?['nombre'] ?? ''}'),
            const SizedBox(height: 8),
            Text('Email: ${adminData?['email'] ?? ''}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void mostrarFormularioEmpresa() {
    final nombreController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Crear Nueva Empresa'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreController,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                ),
                TextField(
                  controller: passwordController,
                  decoration: const InputDecoration(labelText: 'Contraseña'),
                  obscureText: true,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      setState(() => isLoading = true);
                      
                      final res = await ApiService.register(
                        nombreController.text.trim(),
                        emailController.text.trim(),
                        passwordController.text.trim(),
                        1,
                      );

                      if (!mounted) return;

                      setState(() => isLoading = false);

                      if (res['status'] == 200 || res['status'] == 201) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Empresa creada exitosamente'),
                            backgroundColor: Colors.green,
                          ),
                        );
                        Navigator.pop(context);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Error: ${res['status']}'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Crear'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ADMIN', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle, color: Colors.white),
            onPressed: mostrarDatosAdmin,
            tooltip: 'Ver datos del admin',
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: logout,
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      body: const Center(
        child: Text(
          'Panel de Administración',
          style: TextStyle(fontSize: 20),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: mostrarFormularioEmpresa,
        backgroundColor: Colors.deepPurple,
        tooltip: 'Crear nueva empresa',
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}