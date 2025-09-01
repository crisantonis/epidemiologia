import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class DBHelper {
  static const String baseUrl = "http://192.168.1.25:8000";

  // Guardar datos del inspector logueado
  static Future<void> saveInspectorData(Map<String, dynamic> inspector) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('inspector_id', inspector['id'].toString());
    await prefs.setString('inspector_nombre', inspector['nombre']);
    await prefs.setString('inspector_usuario', inspector['usuario']);
  }

  // Obtener datos del inspector logueado
  static Future<Map<String, dynamic>?> getInspectorData() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('inspector_id');
    final nombre = prefs.getString('inspector_nombre');
    final usuario = prefs.getString('inspector_usuario');

    if (id != null && nombre != null && usuario != null) {
      return {
        'id': int.parse(id),
        'nombre': nombre,
        'usuario': usuario,
      };
    }
    return null;
  }

  // Cerrar sesión
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('inspector_id');
    await prefs.remove('inspector_nombre');
    await prefs.remove('inspector_usuario');
  }

  // Login de inspector
  static Future<Map<String, dynamic>> loginInspector(String usuario, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/inspectores/login/'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'usuario': usuario,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Error en login: ${response.statusCode}');
    }
  }

  // Registrar nueva casa
  static Future<Map<String, dynamic>> registrarCasa(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/casas/'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Error al registrar casa: ${response.statusCode}');
    }
  }

  // Obtener estadísticas
  static Future<Map<String, dynamic>> obtenerEstadisticas() async {
    final response = await http.get(Uri.parse('$baseUrl/estadisticas/'));

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Error al obtener estadísticas: ${response.statusCode}');
    }
  }

  // Obtener historial de casas del inspector
  static Future<List<dynamic>> obtenerMisCasas(int inspectorId) async {
    final response = await http.get(Uri.parse('$baseUrl/casas/'));

    if (response.statusCode == 200) {
      final todasLasCasas = json.decode(response.body);
      // Filtrar solo las casas del inspector actual
      return todasLasCasas.where((casa) => casa['inspector_id'] == inspectorId).toList();
    } else {
      throw Exception('Error al obtener casas: ${response.statusCode}');
    }
  }
}