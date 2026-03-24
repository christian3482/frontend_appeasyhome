import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class EditarPropiedadScreen extends StatefulWidget {
  final Map data;

  const EditarPropiedadScreen({super.key, required this.data});

  @override
  State<EditarPropiedadScreen> createState() =>
      _EditarPropiedadScreenState();
}

class _EditarPropiedadScreenState extends State<EditarPropiedadScreen> {
  late TextEditingController titulo;
  late TextEditingController descripcion;
  late TextEditingController precio;
  late TextEditingController direccion;

  bool loading = false;

  @override
  void initState() {
    super.initState();

    titulo = TextEditingController(text: widget.data["titulo"]);
    descripcion = TextEditingController(text: widget.data["descripcion"]);
    precio =
        TextEditingController(text: widget.data["precio"].toString());
    direccion = TextEditingController(text: widget.data["direccion"]);
  }

  Future<void> publicar() async {
    if (titulo.text.isEmpty ||
        precio.text.isEmpty ||
        direccion.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Completa los campos")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      await ApiService.actualizarPropiedad(widget.data["id"], {
        "titulo": titulo.text,
        "descripcion": descripcion.text,
        "precio": double.tryParse(precio.text) ?? 0,
        "direccion": direccion.text,
        "publicado": true, // ✅ CORRECTO
      });

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() => loading = false);
  }

  @override
  void dispose() {
    titulo.dispose();
    descripcion.dispose();
    precio.dispose();
    direccion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Editar propiedad")),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: titulo, decoration: const InputDecoration(labelText: "Título")),
            TextField(controller: descripcion, decoration: const InputDecoration(labelText: "Descripción")),
            TextField(controller: precio, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Precio")),
            TextField(controller: direccion, decoration: const InputDecoration(labelText: "Dirección")),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : publicar,
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Publicar propiedad"),
              ),
            )
          ],
        ),
      ),
    );
  }
}