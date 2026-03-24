import 'package:flutter/material.dart';

class EditarCampoScreen extends StatefulWidget {

  final String titulo;
  final String valor;

  const EditarCampoScreen({
    super.key,
    required this.titulo,
    required this.valor,
  });

  @override
  State<EditarCampoScreen> createState() => _EditarCampoScreenState();
}

class _EditarCampoScreenState extends State<EditarCampoScreen> {

  late TextEditingController controller;

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(text: widget.valor);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.titulo),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            TextField(
              controller: controller,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Escribe aquí",
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {

                  String valor = controller.text.trim();

                  Navigator.pop(context, valor);
                },
                child: const Text("Guardar"),
              ),
            )

          ],
        ),
      ),
    );
  }
}