import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class NotificacionesService {
  final String baseUrl = 'http://localhost:3000/api';

  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    return {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'};
  }

  Future<List<dynamic>> getMisNotificaciones() async {
    final headers = await _headers();
    final response = await http.get(Uri.parse('$baseUrl/notificaciones'), headers: headers);
    return jsonDecode(response.body);
  }

  Future<void> marcarLeida(int id) async {
    final headers = await _headers();
    await http.put(Uri.parse('$baseUrl/notificaciones/$id/leida'), headers: headers);
  }
}