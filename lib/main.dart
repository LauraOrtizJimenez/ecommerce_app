import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/admin_dashboard.dart';
import 'screens/empresa_dashboard.dart';
import 'screens/cliente_dashboard.dart';
import 'services/api_service.dart';
import 'models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/carrito_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('token');
  final rol = prefs.getInt('rol');
  runApp(MyApp(token: token, rol: rol));
}

class MyApp extends StatelessWidget {
  final String? token;
  final int? rol;
  const MyApp({super.key, required this.token, required this.rol});

  @override
  Widget build(BuildContext context) {
    Widget home = const LoginScreen();
    if (token != null && rol != null) {
      if (rol == 0) home = const AdminDashboard();
      else if (rol == 1) home = const EmpresaDashboard();
      else home = const ClienteDashboard();
    }

    return MaterialApp(
      title: 'Ecommerce App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: home,
      routes: {
        '/login': (_) => const LoginScreen(),
        '/admin': (_) => const AdminDashboard(),
        '/empresa': (_) => const EmpresaDashboard(),
        '/cliente': (_) => const ClienteDashboard(),
      },
    );
  }
}
