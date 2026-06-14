import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'editar_propiedad_screen.dart';

class MisPropiedadesScreen extends StatefulWidget {
  const MisPropiedadesScreen({super.key});

  @override
  State<MisPropiedadesScreen> createState() => _MisPropiedadesScreenState();
}

class _MisPropiedadesScreenState extends State<MisPropiedadesScreen> {
  List<Map<String, dynamic>> propiedades = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    cargar();
  }

  Future<void> cargar() async {
    final data = await ApiService.getMisPropiedades();

    setState(() {
      propiedades = List<Map<String, dynamic>>.from(data);
      loading = false;
    });
  }

  Future<void> eliminar(String id) async {
    await ApiService.eliminarPropiedad(id);

    setState(() {
      propiedades.removeWhere((p) => p["id"].toString() == id);
    });

    Navigator.pop(context, true);
  }

  void confirmarEliminar(String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar propiedad"),
        content: const Text("¿Estás seguro?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await eliminar(id);
            },
            child: const Text("Eliminar", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  /// 🖼 WIDGET DE IMAGEN (REUTILIZABLE)
  Widget buildImagen(String? imagen) {
    if (imagen != null && imagen.isNotEmpty) {
      return Image.network(
        imagen,
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,

        /// 🔄 loading
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            height: 180,
            color: Colors.grey[200],
            child: const Center(child: CircularProgressIndicator()),
          );
        },

        /// ❌ error
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: 180,
            color: Colors.grey[300],
            child: const Center(child: Icon(Icons.image_not_supported)),
          );
        },
      );
    }

    /// 📦 fallback (sin internet)
    return Container(
      height: 180,
      color: Colors.grey[300],
      child: const Center(child: Icon(Icons.image)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mis propiedades")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: propiedades.length,
              itemBuilder: (_, i) {
                final p = propiedades[i];

                final imagen = p["imagen"] != null
                    ? "${ApiService.baseUrl}/uploads/propiedades/${p["imagen"]}"
                    : null;
                print("URL IMAGEN:");
                print(imagen);
                
                return GestureDetector(
                  onTap: () async {
                    final actualizado = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditarPropiedadScreen(data: p),
                      ),
                    );

                    if (actualizado == true) {
                      cargar();

                      Navigator.pop(context, true);
                    }
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 8),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// 🖼 IMAGEN
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                          child: buildImagen(imagen),
                        ),

                        /// 📄 INFO
                        Padding(
                          padding: const EdgeInsets.all(15),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p["titulo"] ?? "",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                p["direccion"] ?? "",
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                              const SizedBox(height: 10),

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "S/ ${p["precio"]}",
                                    style: const TextStyle(
                                      color: Colors.blue,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  /// 🗑 ELIMINAR
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () =>
                                        confirmarEliminar(p["id"].toString()),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
