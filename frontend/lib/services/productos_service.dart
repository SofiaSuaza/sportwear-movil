import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ProductosService {
  final String baseUrl = 'http://localhost:3000/api';

  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    return {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'};
  }

  Future<List<dynamic>> getCategorias() async {
    final response = await http.get(Uri.parse('$baseUrl/productos/categorias'));
    return jsonDecode(response.body);
  }

  Future<List<dynamic>> getProductos({String? categoriaId, String? busqueda, String? talla, String? color}) async {
    String url = '$baseUrl/productos?';
    if (categoriaId != null) url += 'categoria_id=$categoriaId&';
    if (busqueda != null) url += 'busqueda=$busqueda&';
    if (talla != null) url += 'talla=$talla&';
    if (color != null) url += 'color=$color&';
    final response = await http.get(Uri.parse(url));
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> getProductoById(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/productos/$id'));
    return jsonDecode(response.body);
  }

  Future<List<dynamic>> getImagenesProducto(int productoId) async {
    final response = await http.get(Uri.parse('$baseUrl/productos/$productoId'));
    final data = jsonDecode(response.body);
    return data['imagenes'] ?? [];
  }
}