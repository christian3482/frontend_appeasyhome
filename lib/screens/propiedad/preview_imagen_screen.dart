import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';

class PreviewImagenPropiedadScreen extends StatelessWidget {
  final XFile image;
  final Function(XFile) onConfirm;

  const PreviewImagenPropiedadScreen({
    super.key,
    required this.image,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Vista previa")),

      body: Column(
        children: [
          Expanded(
            child: Center(
              child: kIsWeb
                  ? Image.network(image.path)
                  : Image.file(File(image.path)),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  onConfirm(image);
                  Navigator.pop(context);
                },
                child: const Text("Usar esta imagen"),
              ),
            ),
          ),
        ],
      ),
    );
  }
}