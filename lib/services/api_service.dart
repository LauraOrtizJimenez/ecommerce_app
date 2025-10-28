import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/producto.dart';
import '../models/user.dart';
import '../models/pedido.dart';

class ApiService {
  // <<< Cambia aquí si la URL cambia >>>
  static const String baseUrl = "https://app-251026193128.azurewebsites.net";

  // Auth
  static Future<Map<String,dynamic>> login(String email, String password) async {
    final uri = Uri.parse('$baseUrl/api/Auth/login');
    final res = await http.post(uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}));
    return {'status': res.statusCode, 'body': res.body};
  }

  static Future<Map<String,dynamic>> register(String nombre, String email, String password, int rol) async {
    final uri = Uri.parse('$baseUrl/api/Auth/register');
    final res = await http.post(uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'nombre': nombre, 'email': email, 'password': password, 'rol': rol.toString(),}));
    return {'status': res.statusCode, 'body': res.body};
  }

  // Helpers
  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<Map<String,String>> _authHeader() async {
    final token = await _getToken();
    return token != null ? {'Content-Type':'application/json', 'Authorization':'Bearer $token'} : {'Content-Type':'application/json'};
  }

  // Users (companies)
  static Future<List<User>> getCompanies() async {
    try {
      // Primero verificar que tenemos un token válido
      final token = await _getToken();
      print('Token actual para obtener empresas: $token');
      
      // Obtener todos los usuarios primero
      var uri = Uri.parse('$baseUrl/api/users');
      var headers = await _authHeader();
      
      print('Intentando obtener usuarios de: $uri');
      print('Headers: $headers');
      
      var res = await http.get(uri, headers: headers);
      
      print('Status Code: ${res.statusCode}');
      print('Respuesta: ${res.body}');
      
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List;
        print('Lista decodificada de usuarios: $list');
        
        // Filtrar solo empresas (rol=1)
        final companies = <User>[];
        for (var item in list) {
          try {
            print('Procesando usuario: $item');
            final rol = item['rol'] ?? item['Rol'];
            print('Rol del usuario: $rol');
            
            if (rol == 1) {
              final empresa = User.fromJson(item);
              companies.add(empresa);
              print('Empresa agregada: ${empresa.nombre} (ID: ${empresa.id})');
            }
          } catch (e) {
            print('Error al convertir empresa: $e');
            print('Datos problemáticos: $item');
          }
        }
        
        print('Total de empresas encontradas: ${companies.length}');
        if (companies.isEmpty) {
          print('ADVERTENCIA: No se encontraron empresas en la lista de usuarios');
          // Intentar obtener empresas específicamente
          uri = Uri.parse('$baseUrl/api/users/empresas');
          res = await http.get(uri, headers: headers);
          
          if (res.statusCode == 200) {
            final empresasList = jsonDecode(res.body) as List;
            print('Lista de empresas específica: $empresasList');
            
            for (var item in empresasList) {
              try {
                companies.add(User.fromJson(item));
                print('Empresa agregada de ruta específica: ${item['nombre']}');
              } catch (e) {
                print('Error al convertir empresa de ruta específica: $e');
              }
            }
          }
        }
        
        print('Total final de empresas: ${companies.length}');
        return companies;
      } else {
        print('Error en la respuesta: ${res.statusCode}');
        print('Cuerpo de error: ${res.body}');
        
        // Intentar con la ruta específica de empresas como último recurso
        uri = Uri.parse('$baseUrl/api/users/empresas');
        res = await http.get(uri, headers: headers);
        
        if (res.statusCode == 200) {
          final list = jsonDecode(res.body) as List;
          return list.map((e) => User.fromJson(e)).toList();
        }
        
        return [];
      }
    } catch (e, stackTrace) {
      print('Error al obtener empresas: $e');
      print('Stack trace: $stackTrace');
      return [];
    }
  }

  // Productos
  static Future<List<Producto>> getAllProductos() async {
    final uri = Uri.parse('$baseUrl/api/Productos');
    final headers = await _authHeader();
    final res = await http.get(uri, headers: headers);
    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List;
      return list.map((e) => Producto.fromJson(e)).toList();
    }
    return [];
  }

  static Future<List<Producto>> getProductosByEmpresa(int empresaId, {String? empresaNombre}) async {
  try {
    final uri = Uri.parse('$baseUrl/api/Productos');
    final headers = await _authHeader();
    final res = await http.get(uri, headers: headers);

    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List;
      final productos = list.map((e) => Producto.fromJson(e)).toList();

      // 🔥 Filtrar por nombre de empresa (ya que el backend no usa empresaId)
      if (empresaNombre != null && empresaNombre.isNotEmpty) {
        final filtrados = productos.where((p) =>
        (p.empresa?.toLowerCase() ?? '') == empresaNombre.toLowerCase()
        ).toList();


        print('Productos filtrados por nombre de empresa "$empresaNombre": ${filtrados.length}');
        return filtrados;
      }

      // Si no se pasó empresaNombre, devolvemos todo
      return productos;
    }

    print('Error al obtener productos: ${res.statusCode}');
    return [];
  } catch (e) {
    print('Error en getProductosByEmpresa: $e');
    return [];
  }
}
  static Future<bool> crearProducto(Producto p) async {
    final uri = Uri.parse('$baseUrl/api/Productos');
    final headers = await _authHeader();
    final res = await http.post(uri, headers: headers, body: jsonEncode(p.toJsonCreate()));
    return res.statusCode == 200 || res.statusCode==201;
  }

  // Pedidos (ProductoLoan)
  static Future<bool> crearPedido(String empresaNombre, int productoId, int cantidad, double precio) async {
    final uri = Uri.parse('$baseUrl/api/ProductosLoan');
    final headers = await _authHeader();
    
    final double total = precio * cantidad;
    
    // Crear el objeto con el formato correcto
    final pedidoData = {
      'empresaNombre': empresaNombre,
      'EmpresaNombre': empresaNombre,
      'productoId': productoId,
      'ProductoId': productoId,
      'cantidad': cantidad,
      'Cantidad': cantidad,
      'precio': precio,
      'Precio': precio,
      'total': total,
      'Total': total,
      'estado': 2,
      'Estado': 2,
      // Agregar más información para debug
      'precioUnitario': precio,
      'PrecioUnitario': precio,
      'calculatedTotal': total
    };
    
    print('Creando pedido con datos: $pedidoData');
    print('Precio unitario: $precio');
    print('Cantidad: $cantidad');
    print('Total calculado: $total');
    
    final res = await http.post(
      uri, 
      headers: headers,
      body: jsonEncode(pedidoData)
    );
    
    print('Respuesta al crear pedido:');
    print('Status Code: ${res.statusCode}');
    print('Cuerpo: ${res.body}');
    
    return res.statusCode == 200 || res.statusCode == 201;
  }

  static Future<List<Pedido>> getMisPedidos() async {
  print('Obteniendo pedidos del usuario...');
  final uri = Uri.parse('$baseUrl/api/ProductosLoan');
  final headers = await _authHeader();
  print('URL: $uri');
  print('Headers: $headers');

  try {
    // 🔹 Obtener todos los productos para tener acceso a los precios
    final productosRes = await http.get(
      Uri.parse('$baseUrl/api/Productos'),
      headers: headers,
    );

    final productos = productosRes.statusCode == 200
        ? (jsonDecode(productosRes.body) as List)
            .map((p) => {
                  'id': p['id'],
                  'precio': (p['precio'] is int)
                      ? (p['precio'] as int).toDouble()
                      : double.tryParse(p['precio'].toString()) ?? 0.0
                })
            .toList()
        : [];

    print('Productos obtenidos para referencia: $productos');

    // 🔹 Obtener los pedidos
    final res = await http.get(uri, headers: headers);
    print('Status Code pedidos: ${res.statusCode}');
    print('Respuesta pedidos: ${res.body}');

    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List;
      print('Lista de pedidos decodificada: $list');

      return list.map((e) {
        var pedidoData = Map<String, dynamic>.from(e);
        print('Procesando pedido raw: $pedidoData');

        // 🔹 Obtener el productoId y cantidad
        final productoId = pedidoData['productoId'] ?? pedidoData['ProductoId'];
        var cantidad = pedidoData['cantidad'] ?? pedidoData['Cantidad'] ?? 0;
        if (cantidad is String) {
          cantidad = int.tryParse(cantidad) ?? 0;
        }

        // 🔹 Buscar el precio del producto
        var precio = 0.0;
        if (productoId != null) {
          final productoEncontrado = productos.firstWhere(
            (p) => p['id'] == productoId,
            orElse: () => {'precio': 0.0},
          );
          precio = productoEncontrado['precio'] ?? 0.0;
        }

        // 🔹 Usar el total del backend si existe, o calcularlo si falta
        double totalBackend = 0.0;
        try {
          totalBackend =
              (pedidoData['total'] ?? pedidoData['Total'] ?? 0).toDouble();
        } catch (_) {}

        final double totalFinal =
            totalBackend > 0 ? totalBackend : (precio * cantidad).toDouble();

        pedidoData['total'] = totalFinal;
        pedidoData['Total'] = totalFinal;

        // 🔹 Mantener precio unitario también
        pedidoData['precioUnitario'] =
            (pedidoData['precioUnitario'] ?? precio).toDouble();

        print('Pedido procesado:');
        print('  Producto ID: $productoId');
        print('  Precio unitario: ${pedidoData['precioUnitario']}');
        print('  Cantidad: $cantidad');
        print('  Total mostrado: $totalFinal');

        return Pedido.fromJson(pedidoData);
      }).toList();
    }

    print('Error en la respuesta: ${res.statusCode}');
    print('Cuerpo de error: ${res.body}');
    return [];
  } catch (e, stackTrace) {
    print('Error al obtener pedidos: $e');
    print('Stack trace: $stackTrace');
    return [];
  }
}


    // Obtener datos del usuario autenticado
  static Future<Map<String, dynamic>?> getUserInfo() async {
    try {
      final uri = Uri.parse('$baseUrl/api/Auth/user-info');
      final headers = await _authHeader();
      final res = await http.get(uri, headers: headers);

      print('GET /api/Auth/user-info => ${res.statusCode}');
      print('Response: ${res.body}');

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        // Guardar en local storage
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('nombre', data['nombre'] ?? '');
        await prefs.setString('email', data['email'] ?? '');
        await prefs.setInt('rol', data['rol'] ?? -1);
        return data;
      } else {
        print('Error al obtener información del usuario: ${res.body}');
        return null;
      }
    } catch (e) {
      print('Excepción al obtener user-info: $e');
      return null;
    }
  }
    // 🔹 Actualizar un producto existente
  static Future<bool> actualizarProducto(Producto producto) async {
  final url = Uri.parse('$baseUrl/api/Productos/${producto.id}');
  try {
    final headers = await _authHeader();
    headers['Content-Type'] = 'application/json'; // ✅ importante

    final body = jsonEncode({
      'id': producto.id,
      'nombre': producto.nombre,
      'datos': producto.datos,
      'precio': producto.precio,
      'stock': producto.stock,
      'empresaId': producto.empresaId,
    });

    final response = await http.put(url, headers: headers, body: body);

    print('👉 URL: $url');
    print('👉 Status: ${response.statusCode}');
    print('👉 Body: ${response.body}');

    // Acepta 200 (OK) o 204 (sin contenido) como válidos
    return response.statusCode == 200 || response.statusCode == 204;
  } catch (e) {
    print('❌ Error al actualizar producto: $e');
    return false;
  }
}
    // ============================================================
  // 🔹 CARRITO LOCAL (solo frontend)
  // ============================================================

  static const _cartKey = 'carrito_local';

  /// Guarda un producto en el carrito local por 30 minutos
  static Future<void> addToCart(Producto producto, int cantidad) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList(_cartKey) ?? [];

    // Expira en 30 minutos
    final expiry = DateTime.now().add(Duration(minutes: 30)).toIso8601String();

    final item = jsonEncode({
      'id': producto.id,
      'nombre': producto.nombre,
      'empresa': producto.empresa,
      'precio': producto.precio,
      'cantidad': cantidad,
      'expiry': expiry,
    });

    existing.add(item);
    await prefs.setStringList(_cartKey, existing);
    print('✅ Producto agregado al carrito: ${producto.nombre}');
  }

  /// Obtiene todos los productos válidos (no expirados)
  static Future<List<Map<String, dynamic>>> getCart() async {
    final prefs = await SharedPreferences.getInstance();
    final items = prefs.getStringList(_cartKey) ?? [];
    final now = DateTime.now();

    final valid = <Map<String, dynamic>>[];
    for (var item in items) {
      final data = jsonDecode(item);
      final expiry = DateTime.parse(data['expiry']);
      if (expiry.isAfter(now)) valid.add(data);
    }

    // Actualizar carrito sin expirados
    await prefs.setStringList(
        _cartKey, valid.map((e) => jsonEncode(e)).toList());

    print('🛒 Carrito actual: $valid');
    return valid;
  }

  /// Elimina un producto por ID
  static Future<void> removeFromCart(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final items = prefs.getStringList(_cartKey) ?? [];
    final updated =
        items.where((item) => jsonDecode(item)['id'] != id).toList();

    await prefs.setStringList(_cartKey, updated);
    print('🗑️ Producto eliminado del carrito (id: $id)');
  }

  /// Vacía completamente el carrito
  static Future<void> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cartKey);
    print('🧹 Carrito vaciado');
  }

  /// Confirma el carrito → crea pedidos reales en backend
  static Future<bool> confirmarCarrito() async {
    final carrito = await getCart();
    bool ok = true;

    for (var item in carrito) {
      final success = await crearPedido(
        item['empresa'] ?? '',
        item['id'],
        item['cantidad'],
        (item['precio'] as num).toDouble(),
      );
      if (!success) ok = false;
    }

    if (ok) await clearCart();
    print(ok ? '✅ Pedido confirmado' : '⚠️ Error al confirmar pedido');
    return ok;
  }


}
