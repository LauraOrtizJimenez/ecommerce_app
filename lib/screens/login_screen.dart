import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool loading = false;
  String? error;

  void doLogin() async {
    setState(() { loading = true; error = null; });
    final res = await ApiService.login(_email.text.trim(), _password.text.trim());
    setState(() { loading = false; });
    if (res['status'] == 200) {
      final body = jsonDecode(res['body']);
      final token = body['token'] ?? body['Token'] ?? body['token'] ?? '';
      // decode role from token payload quickly (no validation) or backend also returns rol
      // For safety, decode payload:
      final parts = token.split('.');
      if (parts.length >= 2) {
        final payload = base64Url.normalize(parts[1]);
        final decoded = utf8.decode(base64Url.decode(payload));
        final map = jsonDecode(decoded);
        final rolStr = map['http://schemas.microsoft.com/ws/2008/06/identity/claims/role'] ?? map['role'] ?? map['rol'];
        final idStr = map['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier'] ?? map['nameidentifier'];
        final rol = int.tryParse(rolStr?.toString() ?? '') ?? int.tryParse(map['rol']?.toString() ?? '') ?? 0;
        final userId = int.tryParse(idStr?.toString() ?? '') ?? 0;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        await prefs.setInt('rol', rol);
        await prefs.setInt('userId', userId);
        await prefs.setString('nombre', body['nombre'] ?? '');
        await prefs.setString('email', body['email'] ?? '');

        if (rol == 0) Navigator.pushReplacementNamed(context, '/admin');
        else if (rol == 1) Navigator.pushReplacementNamed(context, '/empresa');
        else Navigator.pushReplacementNamed(context, '/cliente');
        return;
      }
      setState(() { error = 'Token inválido'; });
    } else {
      setState(() { error = 'Error al iniciar sesión (${res['status']})'; });
    }
  }

  void goRegister() => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen()));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
          TextField(controller: _password, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
          const SizedBox(height: 12),
          if (error != null) Text(error!, style: const TextStyle(color: Colors.red)),
          ElevatedButton(onPressed: loading ? null : doLogin, child: loading ? const CircularProgressIndicator() : const Text('Login')),
          TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())), child: const Text('Register'))
        ]),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nombre = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  int _rol = 2; // default to client

  void doRegister() async {
    final res = await ApiService.register(_nombre.text.trim(), _email.text.trim(), _password.text.trim(), _rol);
    if (res['status'] == 200 || res['status']==201) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Registrado correctamente. Inicia sesión.')));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error registrando: ${res['status']}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Register')), body: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        TextField(controller: _nombre, decoration: const InputDecoration(labelText: 'Nombre')),
        TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
        TextField(controller: _password, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
        DropdownButton<int>(value: _rol, items: const [
          DropdownMenuItem(value: 0, child: Text('Admin')),
          DropdownMenuItem(value: 1, child: Text('Empresa')),
          DropdownMenuItem(value: 2, child: Text('Cliente')),
        ], onChanged: (v){ if(v!=null) setState(()=>_rol=v); }),
        const SizedBox(height: 12),
        ElevatedButton(onPressed: doRegister, child: const Text('Register'))
      ]),
    ));
  }
}
