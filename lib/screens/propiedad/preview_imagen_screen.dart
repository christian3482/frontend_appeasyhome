import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';


class PreviewImagenPropiedadScreen extends StatelessWidget {
  final XFile image;
  final Function(XFile) onConfirm;

  const PreviewImagenPropiedadScreen({
    super.key,
    required this.image,
    required this.onConfirm,
  });

  Future<Widget> _buildImage() async {
    final bytes = await image.readAsBytes();

    return Image.memory(
      bytes,
      fit: BoxFit.contain,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Vista previa")),

      body: Column(
        children: [
          Expanded(
            child: Center(
              child: FutureBuilder<Widget>(
                future: _buildImage(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }
                  return snapshot.data!;
                },
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  print("IMAGEN CONFIRMADA"); 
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