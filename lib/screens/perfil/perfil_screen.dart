import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/api_service.dart';
import 'dart:io';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  String nombre = "";
  String email = "";
  String telefono = "";
  String foto = "";
  String rol = "";

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadUser(); // 🔥 MEJOR AQUÍ
  }

  Future<void> loadUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      /// 🔥 LOGIN NORMAL
      String userId = prefs.getString("userId") ?? "";

      if (userId.isEmpty) {
        setState(() => loading = false);
        return;
      }

      final user = await ApiService.getUser(userId);

      String fotoTemp = "";

      /// 🔥 FOTO DIRECTA
      if (user["foto"] != null && user["foto"].toString().isNotEmpty) {
        fotoTemp = user["foto"];
      }

      /// 🔥 FOTO EN PERFIL_DETALLE
      final detalle = user["perfil_detalle"];

      if (fotoTemp.isEmpty && detalle != null && detalle is Map) {
        fotoTemp = detalle["foto"] ?? "";
      }

      /// 🔥 URL COMPLETA
      final fotoUrl = fotoTemp.isNotEmpty
          ? "${ApiService.baseUrl}/uploads/perfiles/$fotoTemp"
          : "";

      if (!mounted) return;
      String rolTemp = (user["rol"] ?? "").toString().toLowerCase();

      if (rolTemp == "usuario" || rolTemp == "guest") {
        rolTemp = "huesped";
      }
      setState(() {
        nombre = user["nombre"] ?? "";
        email = user["email"] ?? "";
        telefono = user["telefono"] ?? "";
        foto = fotoUrl;
        rol = rolTemp;
        loading = false;
      });
    } catch (e) {
      debugPrint("ERROR LOAD USER: $e");

      if (!mounted) return;

      setState(() {
        loading = false;
      });
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.clear();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(context, "/login", (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 60),

              /// 🖼 FOTO
              CircleAvatar(
                radius: 80,
                backgroundColor: Colors.black87,
                backgroundImage: foto.isNotEmpty
                    ? (foto.startsWith("http")
                          ? NetworkImage(
                              "$foto?${DateTime.now().millisecondsSinceEpoch}",
                            )
                          : FileImage(File(foto)) as ImageProvider)
                    : null,
                child: foto.isEmpty
                    ? Text(
                        nombre.isNotEmpty ? nombre[0].toUpperCase() : "U",
                        style: const TextStyle(
                          fontSize: 40,
                          color: Colors.white,
                        ),
                      )
                    : null,
              ),

              const SizedBox(height: 15),

              /// 👤 NOMBRE
              Text(
                nombre,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 5),

              /// 🧑‍💼 ROL
              Text(
                rol.toUpperCase(),
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 40),

              /// 👁 VER PERFIL
              cardButton(
                icon: Icons.person_outline,
                title: "Ver perfil",
                onTap: () async {
                  final newFoto = await Navigator.pushNamed(
                    context,
                    "/verPerfil",
                  );

                  if (!mounted) return;

                  if (newFoto != null && newFoto is String) {
                    setState(() {
                      if (newFoto.startsWith("http")) {
                        foto = newFoto;
                      } else {
                        foto =
                            "${ApiService.baseUrl}/uploads/perfiles/$newFoto";
                      }
                    });
                  } else {
                    loadUser();
                  }
                },
              ),

              const SizedBox(height: 15),

              /// ⚙️ CONFIG
              cardButton(
                icon: Icons.settings_outlined,
                title: "Configuración de la cuenta",
                onTap: () {
                  Navigator.pushNamed(context, "/configuracion");
                },
              ),

              const SizedBox(height: 15),

              /// 🚪 LOGOUT
              cardButton(
                icon: Icons.logout,
                title: "Cerrar sesión",
                onTap: logout,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget cardButton({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
        ),
        child: Row(
          children: [
            Icon(icon),
            const SizedBox(width: 15),
            Expanded(child: Text(title, style: const TextStyle(fontSize: 16))),
            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }
}
