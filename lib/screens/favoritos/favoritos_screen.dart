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
      favoritos.removeWhere((p) => p["id"] == id);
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
            padding: const EdgeInsets.only(
              right: 10,),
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
          : ListView(
              children: favoritos.map((p) {
                return Card(
                  margin: const EdgeInsets.all(10),

                  child: ListTile(
                    leading: Image.network(
                      p["imagen"] ?? "",
                      width: 60,
                      fit: BoxFit.cover,
                    ),

                    title: Text(p["titulo"] ?? ""),
                    subtitle: Text(p["direccion"] ?? ""),

                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text("\$${p["precio"]}"),

                        /// 🔥 BOTÓN ❌ SOLO SI MODO ELIMINAR
                        if (modoEliminar)
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.red),
                            onPressed: () => eliminarFavorito(p["id"]),
                          ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
    );
  }
}
