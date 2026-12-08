import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';

class ApiService {
  static const String baseUrl = "https://perhaps-fitted-coupled-environments.trycloudflare.com/";

  // =========================
  // 🔐 HEADERS CON TOKENs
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
  // 🧠 HANDLE RESPONSE (GLOBAL)
  // =========================
  static dynamic _handleResponse(http.Response response) {
    if (response.body.isEmpty) {
      throw Exception("Respuesta vacía del servidor");
    }

    final decoded = jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    } else {
      if (decoded is Map<String, dynamic>) {
        throw Exception(decoded["message"] ?? "Error en la API");
      }

      throw Exception("Error en la API");
    }
  }

  // =========================
  // 🔥 HELPER: LIST → MAP
  // =========================
  static Map<String, dynamic> _asMap(dynamic data) {
    if (data is List) {
      return data.isNotEmpty ? data[0] : {};
    }
    return data;
  }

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
    await prefs.setString("role", data["user"]["rol"] ?? "huesped");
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

    return _asMap(_handleResponse(response));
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

    return _asMap(_handleResponse(response));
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

    return _asMap(_handleResponse(response));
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

    return _asMap(_handleResponse(response));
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

    return _asMap(_handleResponse(response));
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

    return _handleResponse(response);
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

    return _asMap(_handleResponse(response));
  }

  // =========================
  // 🗑 ELIMINAR PROPIEDAD
  // =========================
  static Future<void> eliminarPropiedad(String id) async {
    final headers = await getHeaders();

    final response = await http.delete(
      Uri.parse("$baseUrl/propiedades/$id"),
      headers: headers,
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception("Error al eliminar propiedad");
    }
  }

  // =========================
  // 📸 SUBIR FOTO PERFIL
  // =========================
  static Future<String?> subirFotoPerfil(File imageFile) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString("token");
      final userId = prefs.getString("userId");

      if (token == null || userId == null) {
        throw Exception("Sesión no válida");
      }

      var request = http.MultipartRequest(
        'POST',
        Uri.parse("$baseUrl/perfil_detalle/$userId/upload-photo"),
      );

      request.headers['Authorization'] = 'Bearer $token';

      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          imageFile.path,
          filename: basename(imageFile.path),
        ),
      );

      final streamedResponse = await request.send();

      final response = await http.Response.fromStream(streamedResponse);

      final data = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data["foto"];
      } else {
        throw Exception(data["message"] ?? "Error al subir foto");
      }
    } catch (e) {
      throw Exception("Error subirFotoPerfil: $e");
    }
  }

  // =========================
  // 🏠 SUBIR IMAGEN PROPIEDAD
  // =========================
  static Future<String?> subirImagenPropiedad(File imageFile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      if (token == null) {
        throw Exception("Sesión no válida");
      }

      var request = http.MultipartRequest(
        'POST',
        Uri.parse("$baseUrl/propiedades/upload-image"),
      );

      request.headers['Authorization'] = 'Bearer $token';

      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          imageFile.path,
          filename: basename(imageFile.path),
        ),
      );

      print("PATH IMAGEN:");
      print(imageFile.path);

      final streamedResponse = await request.send();

      print("STATUS CODE:");
      print(streamedResponse.statusCode);

      final response = await http.Response.fromStream(streamedResponse);

      print("BODY RESPONSE:");
      print(response.body);

      if (response.body.isEmpty) {
        throw Exception("Respuesta vacía del servidor");
      }

      final data = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        print("IMAGEN SUBIDA OK");

        return data["imagen"];
      } else {
        print("ERROR BACKEND:");
        print(data);

        throw Exception(data["message"] ?? "Error al subir imagen");
      }
    } catch (e) {
      print("ERROR COMPLETO:");
      print(e);

      throw Exception("Error subirImagenPropiedad: $e");
    }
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

    return _handleResponse(response);
  }

  // =========================
  // ❤️ FAVORITOS
  // =========================
  static Future<void> toggleFavorito(String propiedadId) async {
    final headers = await getHeaders();

    final response = await http.post(
      Uri.parse("$baseUrl/favoritos/$propiedadId"),
      headers: headers,
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception("Error al guardar favorito");
    }
  }

  static Future<List<dynamic>> getFavoritos() async {
    final headers = await getHeaders();

    final response = await http.get(
      Uri.parse("$baseUrl/favoritos"),
      headers: headers,
    );

    return _handleResponse(response);
  }

  // =========================
  // 📅 RESERVAS
  // =========================
  static Future<Map<String, dynamic>> crearReserva(Map data) async {
    final headers = await getHeaders();

    final response = await http.post(
      Uri.parse("$baseUrl/reservas/mis-reservas"),
      headers: headers,
      body: jsonEncode(data),
    );

    return _asMap(_handleResponse(response));
  }

  static Future<List<dynamic>> getMisReservas() async {
    final headers = await getHeaders();

    final response = await http.get(
      Uri.parse("$baseUrl/reservas"),
      headers: headers,
    );

    return _handleResponse(response);
  }

  // =========================
  // 📅 DISPONIBILIDAD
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
        "propiedad_id": int.parse(propiedadId),
        "fecha_inicio": inicio.toIso8601String(),
        "fecha_fin": fin.toIso8601String(),
      }),
    );

    final data = _asMap(_handleResponse(response));
    return data["disponible"] == true;
  }

  static Future<Map<String, dynamic>> loginGoogle(Map data) async {
    final response = await http.post(
      Uri.parse("$baseUrl/auth/google"),
      headers: basicHeaders,
      body: jsonEncode(data),
    );

    final result = _handleResponse(response);

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString("token", result["access_token"]);

    await prefs.setString("userId", result["user"]["id"].toString());

    // 🔥 GUARDAR ROL
    await prefs.setString("role", result["user"]["rol"] ?? "huesped");

    return result;
  }
}
