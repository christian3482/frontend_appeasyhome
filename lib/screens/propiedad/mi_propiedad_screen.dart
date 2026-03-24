import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'detalle_propiedad_screen.dart';

class MisPropiedadesScreen extends StatefulWidget {
  const MisPropiedadesScreen({super.key});

  @override
  State<MisPropiedadesScreen> createState() => _MisPropiedadesScreenState();
}

class _MisPropiedadesScreenState extends State<MisPropiedadesScreen> {
  List propiedades = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    cargarPropiedades();
  }

  Future<void> cargarPropiedades() async {
    setState(() => loading = true);

    try {
      final data = await ApiService.getMisPropiedades();
      setState(() {
        propiedades = data;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mis propiedades")),

      body: RefreshIndicator(
        onRefresh: cargarPropiedades,
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : propiedades.isEmpty
            ? const Center(child: Text("No tienes propiedades"))
            : ListView.builder(
                itemCount: propiedades.length,
                itemBuilder: (context, index) {
                  final p = propiedades[index];

                  return GestureDetector(
                    onTap: () async {
                      final actualizado = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetallePropiedadScreen(propiedad: p),
                        ),
                      );

                      if (actualizado == true) {
                        cargarPropiedades();
                      }
                    },

                    child: Card(
                      margin: const EdgeInsets.all(12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(10),

                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: p["imagen"] != null
                              ? Image.network(
                                  p["imagen"],
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  width: 60,
                                  height: 60,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.home),
                                ),
                        ),

                        title: Text(
                          p["titulo"] ?? "",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),

                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p["direccion"] ?? ""),
                            Text("S/ ${p["precio"] ?? 0}"),
                            Text(
                              p["publicado"] == true ? "Publicado" : "Borrador",
                              style: TextStyle(
                                color: p["publicado"] == true
                                    ? Colors.green
                                    : Colors.orange,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
