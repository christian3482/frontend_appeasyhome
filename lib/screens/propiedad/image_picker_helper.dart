import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImagePickerHelper {

  static Future<XFile?> seleccionarImagen(BuildContext context) async {
    final picker = ImagePicker();

    return showModalBottomSheet<XFile?>(
      context: context,
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              const Text(
                "Seleccionar imagen",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),

              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Cámara"),
                onTap: () async {
                  final img = await picker.pickImage(
                    source: ImageSource.camera,
                    imageQuality: 70,
                  );
                  Navigator.pop(context, img);
                },
              ),

              ListTile(
                leading: const Icon(Icons.photo),
                title: const Text("Galería"),
                onTap: () async {
                  final img = await picker.pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 70,
                  );
                  Navigator.pop(context, img);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}