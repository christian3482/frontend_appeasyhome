import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class FavoritosScreen extends StatefulWidget {
  const FavoritosScreen({super.key});

  @override
  State<FavoritosScreen> createState() => _FavoritosScreenState();
}

class _FavoritosScreenState extends State<FavoritosScreen> {
  List<Map<String, dynamic>> favoritos = [];
  bool loading = true;

  /// 🔥 MODO ELIMINAR
  bool modoEliminar = false;

  @override
  void initState() {
    super.initState();
    loadFavoritos();
  }

  Future<void> loadFavoritos() async {
    try {
      final data = await ApiService.getFavoritos();

      setState(() {
        favoritos = List<Map<String, dynamic>>.from(data);
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  /// 🔥 ELIMINAR FAVORITO
  Future<void> eliminarFavorito(String id) async {
    await ApiService.toggleFavorito(id); // mismo endpoint

    setState(() {
      favoritos.removeWhere((p) => p["id"].toString() == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Favoritos"),

        /// 🔥 BOTÓN ACTIVAR ELIMINAR
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: TextButton(
              onPressed: () {
                setState(() {
                  modoEliminar = !modoEliminar;
                });
              },
              child: Text(
                modoEliminar ? "Cancelar" : "Eliminar",
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : favoritos.isEmpty
          ? const Center(child: Text("No hay favoritos"))
          : ListView.builder(
              itemCount: favoritos.length,
              itemBuilder: (_, i) {
                final p = favoritos[i];

                return Container(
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
                      /// 🖼 IMAGEN GRANDE
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                            child: Image.network(
                              p["imagen"] != null &&
                                      p["imagen"].toString().isNotEmpty
                                  ? "${ApiService.baseUrl}/uploads/propiedades/${p["imagen"]}"
                                  : "https://via.placeholder.com/400",
                              height: 180,
                              width: double.infinity,
                              fit: BoxFit.cover,

                              errorBuilder: (_, __, ___) {
                                return Container(
                                  height: 180,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.image_not_supported),
                                );
                              },
                            ),
                          ),

                          /// ❌ ELIMINAR (modo eliminar)
                          if (modoEliminar)
                            Positioned(
                              top: 10,
                              right: 10,
                              child: GestureDetector(
                                onTap: () =>
                                    eliminarFavorito(p["id"].toString()),
                                child: const CircleAvatar(
                                  backgroundColor: Colors.red,
                                  child: Icon(Icons.close, color: Colors.white),
                                ),
                              ),
                            ),
                        ],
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "S/ ${p["precio"]}",
                                  style: const TextStyle(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
