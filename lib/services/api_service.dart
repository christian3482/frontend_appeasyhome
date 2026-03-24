import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://192.168.100.10:3000";

  // =========================
  // 🔐 HEADERS CON TOKEN
  // =========================
  static Future<Map<String, String>> getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    String token = prefs.getString("token") ?? "";

    if (token.isEmpty) {
      throw Exception("Token no encontrado. Inicia sesión nuevamente.");
    }

    return {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    };
  }

  // =========================
  // 🔓 HEADERS SIN TOKEN
  // =========================
  static Map<String, String> basicHeaders = {
    "Content-Type": "application/json",
  };

  // =========================
  // 🔐 LOGIN
  // =========================
  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse("$baseUrl/auth/login"),
      headers: basicHeaders,
      body: jsonEncode({"email": email, "password": password}),
    );

    final data = _handleResponse(response);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("token", data["access_token"]);
    await prefs.setString("userId", data["user"]["id"].toString());

    return data;
  }

  // =========================
  // 📝 REGISTER
  // =========================
  static Future<Map<String, dynamic>> register(
    String nombre,
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse("$baseUrl/auth/register"),
      headers: basicHeaders,
      body: jsonEncode({
        "nombre": nombre,
        "email": email,
        "password": password,
      }),
    );

    return _handleResponse(response);
  }

  // =========================
  // 👤 OBTENER USUARIO
  // =========================
  static Future<Map<String, dynamic>> getUser(String id) async {
    final headers = await getHeaders();

    final response = await http.get(
      Uri.parse("$baseUrl/users/$id"),
      headers: headers,
    );

    return _handleResponse(response);
  }

  // =========================
  // ✏️ ACTUALIZAR USUARIO
  // =========================
  static Future<Map<String, dynamic>> updateUser(String id, Map data) async {
    final headers = await getHeaders();

    final response = await http.patch(
      Uri.parse("$baseUrl/users/$id"),
      headers: headers,
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  // =========================
  // 📄 PERFIL DETALLE
  // =========================
  static Future<Map<String, dynamic>> getPerfilDetalle(String id) async {
    final headers = await getHeaders();

    final response = await http.get(
      Uri.parse("$baseUrl/perfil_detalle/$id"),
      headers: headers,
    );

    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> updatePerfilDetalle(
    String id,
    Map data,
  ) async {
    final headers = await getHeaders();

    final response = await http.patch(
      Uri.parse("$baseUrl/perfil_detalle/$id"),
      headers: headers,
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  // =========================
  // 🏠 CREAR PROPIEDAD
  // =========================
  static Future<Map<String, dynamic>> crearPropiedad(Map data) async {
    final headers = await getHeaders();

    final response = await http.post(
      Uri.parse("$baseUrl/propiedades"),
      headers: headers,
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  // =========================
  // 📋 MIS PROPIEDADES
  // =========================
  static Future<List<dynamic>> getMisPropiedades() async {
    final headers = await getHeaders();

    final prefs = await SharedPreferences.getInstance();
    String userId = prefs.getString("userId") ?? "";

    if (userId.isEmpty) {
      throw Exception("Usuario no autenticado");
    }

    final response = await http.get(
      Uri.parse("$baseUrl/propiedades?usuario_id=$userId"),
      headers: headers,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Error al obtener propiedades");
    }
  }

  // =========================
  // ✏️ ACTUALIZAR PROPIEDAD
  // =========================
  static Future<Map<String, dynamic>> actualizarPropiedad(
    String id,
    Map data,
  ) async {
    final headers = await getHeaders();

    final response = await http.patch(
      Uri.parse("$baseUrl/propiedades/$id"),
      headers: headers,
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  // =========================
  // 🌍 TODAS LAS PROPIEDADES
  // =========================
  static Future<List<dynamic>> getPropiedades() async {
    final headers = await getHeaders();

    final response = await http.get(
      Uri.parse("$baseUrl/propiedades"),
      headers: headers,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Error al obtener propiedades");
    }
  }

  // =========================
  // 🧠 MANEJO GLOBAL DE RESPUESTAS
  // =========================
  static Map<String, dynamic> _handleResponse(http.Response response) {
    final data = jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    } else {
      throw Exception(data["message"] ?? "Error en la API");
    }
  }

  // ❤️ GUARDAR FAVORITO

  static Future<void> toggleFavorito(String propiedadId) async {
    final headers = await getHeaders();

    final response = await http.post(
      Uri.parse("$baseUrl/favoritos/$propiedadId"), // ✅ FIX
      headers: headers,
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception("Error al guardar favorito");
    }
  }

  // 📋 OBTENER FAVORITOS
  static Future<List<dynamic>> getFavoritos() async {
    final headers = await getHeaders();

    final response = await http.get(
      Uri.parse("$baseUrl/favoritos"),
      headers: headers,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Error al obtener favoritos");
    }
  }

  // =========================
  // 📅 CREAR RESERVA
  // =========================
  static Future<Map<String, dynamic>> crearReserva(Map data) async {
    final headers = await getHeaders();

    final response = await http.post(
      Uri.parse("$baseUrl/reservas"),
      headers: headers,
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  // =========================
  // 📋 MIS RESERVAS
  // =========================
  static Future<List<dynamic>> getMisReservas() async {
    final headers = await getHeaders();

    final response = await http.get(
      Uri.parse("$baseUrl/reservas"),
      headers: headers,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Error al obtener reservas");
    }
  }

  // =========================
  // 📅 VERIFICAR DISPONIBILIDAD
  // =========================
  static Future<bool> verificarDisponibilidad({
    required String propiedadId,
    required DateTime inicio,
    required DateTime fin,
  }) async {
    final headers = await getHeaders();

    final response = await http.post(
      Uri.parse("$baseUrl/disponibilidad/verificar"),
      headers: headers,
      body: jsonEncode({
        "propiedad_id": propiedadId,
        "fecha_inicio": inicio.toIso8601String(),
        "fecha_fin": fin.toIso8601String(),
      }),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body);

      
      return data["disponible"] == true;
    } else {
      throw Exception("Error al verificar disponibilidad");
    }
  }
}
