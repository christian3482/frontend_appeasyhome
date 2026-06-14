import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../services/api_service.dart';

class SubirFotoScreen extends StatefulWidget {
  const SubirFotoScreen({super.key});

  @override
  State<SubirFotoScreen> createState() => _SubirFotoScreenState();
}

class _SubirFotoScreenState extends State<SubirFotoScreen> {
  File? image;

  Future pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        image = File(picked.path);
      });
    }
  }

  Future<String?> subirFoto() async {
    if (image == null) return null;

    try {
      final imageUrl = await ApiService.subirFotoPerfil(image!);
      return imageUrl;
    } catch (e) {
      debugPrint("ERROR SUBIENDO FOTO: $e");
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Subir foto de perfil")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            image != null
                ? Image.file(image!, height: 150)
                : const Icon(Icons.person, size: 150),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: pickImage,
              child: const Text("Seleccionar foto"),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: () async {
                if (image == null) return;

                final url = await subirFoto();

                if (!mounted) return;

                Navigator.pop(context, url);
              },
              child: const Text("Subir foto"),
            ),
          ],
        ),
      ),
    );
  }
}
