import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class PedidosService {
  final String baseUrl = 'http://localhost:3000/api';

  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    return {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'};
  }

  Future<Map<String, dynamic>> crearPedido(List<Map<String, dynamic>> items) async {
    final headers = await _headers();
    final response = await http.post(
      Uri.parse('$baseUrl/pedidos'),
      headers: headers,
      body: jsonEncode({'items': items}),
    );
    return jsonDecode(response.body);
  }

  Future<List<dynamic>> getMisPedidos() async {
    final headers = await _headers();
    final response = await http.get(Uri.parse('$baseUrl/pedidos/mis-pedidos'), headers: headers);
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> getPedidoById(int id) async {
    final headers = await _headers();
    final response = await http.get(Uri.parse('$baseUrl/pedidos/$id'), headers: headers);
    return jsonDecode(response.body);
  }

  Future<List<dynamic>> getTodosPedidos() async {
    final headers = await _headers();
    final response = await http.get(Uri.parse('$baseUrl/pedidos/todos'), headers: headers);
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> actualizarEstado(int id, String estado) async {
    final headers = await _headers();
    final response = await http.put(
      Uri.parse('$baseUrl/pedidos/$id/estado'),
      headers: headers,
      body: jsonEncode({'estado': estado}),
    );
    return jsonDecode(response.body);
  }
}