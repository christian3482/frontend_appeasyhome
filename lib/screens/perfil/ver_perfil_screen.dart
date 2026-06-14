import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../perfil/editar_campo_screen.dart';
import '../perfil/preview_foto_screen.dart';
import '../../services/api_service.dart';
import 'dart:io';

class VerPerfilScreen extends StatefulWidget {
  const VerPerfilScreen({super.key});

  @override
  State<VerPerfilScreen> createState() => _VerPerfilScreenState();
}

class _VerPerfilScreenState extends State<VerPerfilScreen> {
  XFile? image;
  String? fotoUrl;
  Map<String, String> perfilData = {};

  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    loadPerfil();
  }

  // =========================
  // 📸 SUBIR FOTO
  // =========================
  Future<String?> subirFoto(XFile img) async {
    try {
      return await ApiService.subirFotoPerfil(File(img.path));
    } catch (e) {
      debugPrint("ERROR SUBIENDO FOTO: $e");
      return null;
    }
  }

  // =========================
  // 📥 CARGAR PERFIL
  // =========================
  Future loadPerfil() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString("userId");

      if (userId == null) return;

      Map<String, dynamic> perfil = {};

      try {
        perfil = await ApiService.getPerfilDetalle(userId);
      } catch (e) {
        perfil = {};
      }

      String fotoTemp = perfil["foto"] ?? "";

      // 🔥 ARMAR URL COMPLETA
      String fotoCompleta = "";

      if (fotoTemp.isNotEmpty) {
        fotoCompleta = "${ApiService.baseUrl}/uploads/perfiles/$fotoTemp";
      }

      setState(() {
        fotoUrl = fotoCompleta;

        perfilData = {
          "viaje_sueno": perfil["viaje_sueno"] ?? "",
          "profesion": perfil["profesion"] ?? "",
          "escuela": perfil["escuela"] ?? "",
          "ubicacion": perfil["ubicacion"] ?? "",
          "habilidad": perfil["habilidad"] ?? "",
          "idiomas": perfil["idiomas"] ?? "",
        };
      });
    } catch (e) {
      debugPrint("ERROR CARGANDO PERFIL: $e");
    }
  }

  // =========================
  // 💾 GUARDAR PERFIL
  // =========================
  Future<bool> guardarPerfil() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString("userId");

      if (userId == null) return false;

      Map<String, dynamic> data = {...perfilData};

      // 🔥 SOLO NOMBRE DEL ARCHIVO
      if (fotoUrl != null && fotoUrl!.isNotEmpty) {
        final nombreArchivo = fotoUrl!.split("/").last.split("?").first;
        data["foto"] = nombreArchivo;
      }

      await ApiService.updatePerfilDetalle(userId, data);

      return true;
    } catch (e) {
      debugPrint("ERROR GUARDANDO PERFIL: $e");
      return false;
    }
  }

  // =========================
  // 📷 SELECCIONAR FOTO
  // =========================
  void seleccionarFoto() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Seleccionar foto",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Cámara"),
                onTap: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo),
                title: const Text("Galería"),
                onTap: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future pickImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 512,
      maxHeight: 512,
    );

    if (pickedFile == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PreviewFotoScreen(
          image: pickedFile,
          onConfirm: (img) async {
            setState(() {
              image = img;
            });
          },
        ),
      ),
    );
  }

  ImageProvider? getAvatar() {
    if (image != null) {
      return FileImage(File(image!.path));
    }

    if (fotoUrl != null && fotoUrl!.isNotEmpty) {
      return NetworkImage("$fotoUrl?${DateTime.now().millisecondsSinceEpoch}");
    }

    return null;
  }

  String obtenerValor(String campo) => perfilData[campo] ?? "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("Edita el perfil"), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 🔥 FOTO + BOTÓN (RESTAURADO BONITO)
            Center(
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  CircleAvatar(
                    radius: 80,
                    backgroundColor: Colors.black87,
                    backgroundImage: getAvatar(),
                    child: getAvatar() == null
                        ? const Text(
                            "C",
                            style: TextStyle(fontSize: 40, color: Colors.white),
                          )
                        : null,
                  ),

                  Positioned(
                    bottom: -10,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        elevation: 2,
                      ),
                      onPressed: seleccionarFoto,
                      icon: const Icon(Icons.camera_alt, size: 16),
                      label: const Text("Agregar"),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Mi perfil",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 20),

            ...buildItems(),

            const SizedBox(height: 40),

            // 🔥 BOTÓN LISTO (RESTAURADO)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (image != null) {
                    final url = await subirFoto(image!);
                    if (url != null) fotoUrl = url;
                  }

                  final ok = await guardarPerfil();

                  if (ok) {
                    Navigator.pop(context, fotoUrl);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Error al guardar perfil")),
                    );
                  }
                },
                child: const Text("Listo"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> buildItems() {
    return [
      perfilItem(
        "viaje_sueno",
        "¿A dónde siempre quisiste viajar?",
        Icons.public,
      ),
      perfilItem("profesion", "¿A qué te dedicas?", Icons.work_outline),
      perfilItem("escuela", "¿Dónde fuiste a la escuela?", Icons.school),
      perfilItem("ubicacion", "¿Dónde vives?", Icons.location_on),
      perfilItem("habilidad", "¿Cuál es tu habilidad?", Icons.star),
      perfilItem("idiomas", "¿Qué idiomas hablas?", Icons.language),
    ];
  }

  Widget perfilItem(String campo, String texto, IconData icon) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon),
          title: Text(
            texto,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(obtenerValor(campo)),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EditarCampoScreen(
                  titulo: texto,
                  valor: obtenerValor(campo),
                ),
              ),
            );

            if (result != null) {
              setState(() {
                perfilData[campo] = result;
              });
            }
          },
        ),
        const Divider(),
      ],
    );
  }
}
