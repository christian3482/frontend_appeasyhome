import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../perfil/perfil_screen.dart';
import '../favoritos/favoritos_screen.dart';
import '../home/detalle_alojamiento_screen.dart';
import '../../services/api_service.dart';
import '../reservas/mis_reservas_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> propiedades = [];
  List<Map<String, dynamic>> propiedadesFiltradas = [];

  bool loading = true;

  String role = "guest";
  int selectedIndex = 0;

  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadRole();
    loadPropiedades();
  }

  /// 🔥 CARGAR
  Future<void> loadPropiedades() async {
    try {
      final data = await ApiService.getPropiedades();

      final lista = List<Map<String, dynamic>>.from(data)
          .where((p) => p["publicado"] == true)
          .toList();

      setState(() {
        propiedades = lista;
        propiedadesFiltradas = lista;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  /// 🔥 BUSCAR
  void buscar(String query) {
    final resultados = propiedades.where((p) {
      final titulo = (p["titulo"] ?? "").toLowerCase();
      return titulo.contains(query.toLowerCase());
    }).toList();

    setState(() {
      propiedadesFiltradas = resultados;
    });
  }

  /// 🔥 ROL
  void loadRole() async {
    final prefs = await SharedPreferences.getInstance();
    String savedRole = prefs.getString("role") ?? "guest";

    setState(() {
      role = savedRole.toLowerCase();
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isHost = role == "anfitrion";

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: _buildBody(isHost),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (isHost && index == 2) {
            Navigator.pushNamed(context, "/crearPropiedad");
            return;
          }

          setState(() {
            selectedIndex = index;
          });
        },
        items: isHost
            ? const [
                BottomNavigationBarItem(icon: Icon(Icons.search), label: "Explorar"),
                BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: "Favoritos"),
                BottomNavigationBarItem(icon: Icon(Icons.add_circle, size: 35), label: "Anunciar"),
                BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: "Reservas"),
                BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: "Perfil"),
              ]
            : const [
                BottomNavigationBarItem(icon: Icon(Icons.search), label: "Explorar"),
                BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: "Favoritos"),
                BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: "Reservas"),
                BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: "Perfil"),
              ],
      ),
    );
  }

  /// 🔥 BODY
  Widget _buildBody(bool isHost) {
    if (selectedIndex == 1) return const FavoritosScreen();

    if (isHost) {
      if (selectedIndex == 4) return const PerfilScreen();
    } else {
      if (selectedIndex == 3) return const MisReservasScreen();
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          /// 🔍 BUSCADOR
          Padding(
            padding: const EdgeInsets.all(15),
            child: TextField(
              controller: searchController,
              onChanged: buscar,
              decoration: InputDecoration(
                hintText: "Buscar propiedades...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          /// 📋 LISTA
          loading
              ? const Center(child: CircularProgressIndicator())
              : propiedadesFiltradas.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text("No hay propiedades"),
                    )
                  : Column(
                      children: propiedadesFiltradas
                          .take(5)
                          .map((p) => propertyCard(p))
                          .toList(),
                    ),
        ],
      ),
    );
  }

  /// 🔥 CARD NUEVO (SIN CLICK GENERAL)
  Widget propertyCard(Map<String, dynamic> p) {
    bool esFavorito = false;

    final titulo = p["titulo"] ?? "";
    final direccion = p["direccion"] ?? "";
    final precio = p["precio"]?.toString() ?? "0";
    final imagen = p["imagen"] ?? "https://via.placeholder.com/400";

    return StatefulBuilder(
      builder: (context, setLocalState) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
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
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    child: Image.network(
                      imagen,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),

                  /// ❤️ FAVORITO
                  Positioned(
                    top: 10,
                    right: 10,
                    child: GestureDetector(
                      onTap: () async {
                        await ApiService.toggleFavorito(p["id"]);
                        setLocalState(() {
                          esFavorito = !esFavorito;
                        });
                      },
                      child: CircleAvatar(
                        backgroundColor: Colors.white,
                        child: Icon(
                          esFavorito
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: Colors.red,
                        ),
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
                      titulo,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      direccion,
                      style: TextStyle(color: Colors.grey[600]),
                    ),

                    const SizedBox(height: 10),

                    /// 💰 PRECIO + BOTÓN
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "S/ $precio",
                          style: const TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),

                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          onPressed: () async {
                            final actualizado = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetalleAlojamientoScreen(propiedad: p),
                              ),
                            );

                            if (actualizado == true) {
                              loadPropiedades();
                            }
                          },
                          child: const Text("Reservar ahora"),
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
    );
  }
}