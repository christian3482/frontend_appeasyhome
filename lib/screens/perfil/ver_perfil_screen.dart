import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../perfil/editar_campo_screen.dart';
import '../perfil/preview_foto_screen.dart';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class VerPerfilScreen extends StatefulWidget {
  const VerPerfilScreen({super.key});

  @override
  State<VerPerfilScreen> createState() => _VerPerfilScreenState();
}

class _VerPerfilScreenState extends State<VerPerfilScreen> {
  XFile? image;
  String? fotoUrl;
  ImageProvider? avatarImage;
  Map<String, String> perfilData = {};

  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    iniciarPerfil();
  }

  Future iniciarPerfil() async {
    await asegurarPerfil();
    await loadPerfil();
  }

  Future asegurarPerfil() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString("userId");

    if (userId == null) return;

    final response = await http.get(
      Uri.parse("http://192.168.100.10:3000/perfil_detalle/$userId"),
    );

    if (response.statusCode == 200 && response.body != "null") {
      return;
    }

    await http.post(
      Uri.parse("http://192.168.100.10:3000/perfil_detalle"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"usuario_id": userId}),
    );
  }

  Future<String?> subirFoto(XFile img) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString("userId");

      if (userId == null) return null;

      final fileName = "$userId.jpg";

      Uint8List bytes = await img.readAsBytes();

      await Supabase.instance.client.storage
          .from('avatars')
          .uploadBinary(
            fileName,
            bytes,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
            ),
          );

      final imageUrl = Supabase.instance.client.storage
          .from('avatars')
          .getPublicUrl(fileName);

      return imageUrl;
    } catch (e) {
      debugPrint("ERROR SUBIENDO FOTO: $e");
      return null;
    }
  }

  Future loadPerfil() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString("userId");

    if (userId == null) return;

    final response = await http.get(
      Uri.parse("http://192.168.100.10:3000/perfil_detalle/$userId"),
    );

    if (response.statusCode != 200) return;

    final data = jsonDecode(response.body);

    final perfil = data;

    setState(() {
      fotoUrl = perfil["foto"];

      if (fotoUrl != null && fotoUrl!.isNotEmpty) {
        avatarImage = NetworkImage(fotoUrl!);
      }

      perfilData = {
        "viaje_sueno": perfil["viaje_sueno"] ?? "",
        "profesion": perfil["profesion"] ?? "",
        "escuela": perfil["escuela"] ?? "",
        "ubicacion": perfil["ubicacion"] ?? "",
        "habilidad": perfil["habilidad"] ?? "",
        "idiomas": perfil["idiomas"] ?? "",
      };
    });
  }

  Future<bool> guardarPerfil() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString("userId");

    if (userId == null) {
      debugPrint("ERROR: userId no encontrado");
      return false;
    }

    Map<String, dynamic> data = {...perfilData};

    if (fotoUrl != null && fotoUrl!.isNotEmpty) {
      data["foto"] = fotoUrl;
    }

    final response = await http.patch(
      Uri.parse("http://192.168.100.10:3000/perfil_detalle/$userId"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );

    return response.statusCode == 200;
  }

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

              if (kIsWeb) {
                avatarImage = NetworkImage(img.path);
              } else {
                avatarImage = FileImage(File(img.path));
              }
            });
          },
        ),
      ),
    );
  }

  String obtenerValor(String campo) {
    return perfilData[campo] ?? "";
  }

  ImageProvider? getAvatar() {
    if (image != null) {
      if (kIsWeb) {
        return NetworkImage(image!.path);
      } else {
        return FileImage(File(image!.path));
      }
    }

    if (fotoUrl != null && fotoUrl!.isNotEmpty) {
      final url = "$fotoUrl?${DateTime.now().millisecondsSinceEpoch}";

      return NetworkImage(url);
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(title: const Text("Edita el perfil"), centerTitle: true),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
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
                      onPressed: seleccionarFoto,
                      icon: const Icon(Icons.camera_alt, size: 16),
                      label: const Text("Agregar"),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            const Text(
              "Mi perfil",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 30),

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

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (image != null) {
                    final url = await subirFoto(image!);

                    if (url != null) {
                      fotoUrl = url;
                    }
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

  Widget perfilItem(String campo, String texto, IconData icon) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon),

          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(texto, style: const TextStyle(fontWeight: FontWeight.bold)),

              const SizedBox(height: 4),

              Text(
                obtenerValor(campo),
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),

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
