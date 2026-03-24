import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/api_service.dart';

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
      String userId = prefs.getString("userId") ?? "";

      if (userId.isEmpty) {
        if (!mounted) return;
        setState(() => loading = false);
        return;
      }

      final user = await ApiService.getUser(userId);

      /// 🔥 PROTEGER perfil_detalle
      String fotoTemp = "";

      final detalle = user["perfil_detalle"];

      if (detalle != null &&
          detalle is List &&
          detalle.isNotEmpty &&
          detalle[0] != null) {
        fotoTemp = detalle[0]["foto"] ?? "";
      }

      if (!mounted) return;

      setState(() {
        nombre = user["nombre"] ?? "";
        email = user["email"] ?? "";
        telefono = user["telefono"] ?? "";
        foto = fotoTemp;
        rol = user["rol"] ?? "";
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (!mounted) return;

    Navigator.pushReplacementNamed(context, "/login");
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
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
                    ? NetworkImage(
                        "$foto?${DateTime.now().millisecondsSinceEpoch}",
                      )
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
                      foto = newFoto;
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
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 6)
          ],
        ),
        child: Row(
          children: [
            Icon(icon),
            const SizedBox(width: 15),
            Expanded(
              child: Text(title, style: const TextStyle(fontSize: 16)),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }
}