import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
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

  Future subirFoto() async {

    final supabase = Supabase.instance.client;
    final userId = supabase.auth.currentUser!.id;

    final fileName = "$userId.jpg";

    await supabase.storage
        .from('avatars')
        .upload(
          fileName,
          image!,
          fileOptions: const FileOptions(upsert: true),
        );

    final imageUrl =
        supabase.storage.from('avatars').getPublicUrl(fileName);

    /// GUARDAR URL EN BACKEND
    await ApiService.updateUser(userId, {
      "foto": imageUrl
    });

    return imageUrl;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Subir foto de perfil"),
      ),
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

                if(image == null) return;

                final url = await subirFoto();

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
