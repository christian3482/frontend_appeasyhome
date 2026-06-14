import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../favoritos/favoritos_screen.dart';
import '../reservas/mis_reservas_screen.dart';
import '../perfil/perfil_screen.dart';
import '../propiedad/propiedades_provider.dart';
import 'detalle_alojamiento_screen.dart';
import '../../services/api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  List<Map<String, dynamic>> filtradas = [];
  String role = "guest";
  int selectedIndex = 0;

  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadRole();
  }

  void buscar(String query, List<Map<String, dynamic>> propiedades) {
    final resultados = propiedades.where((p) {
      final titulo = (p["titulo"] ?? "").toLowerCase();
      return titulo.contains(query.toLowerCase());
    }).toList();

    setState(() {
      filtradas = resultados;
    });
  }

  void loadRole() async {
    final prefs = await SharedPreferences.getInstance();
    String savedRole = prefs.getString("role") ?? "guest";
    
    print("ROL GUARDADO:");
    print(savedRole);
    
    setState(() {
      role = savedRole.trim().toLowerCase();
    });
    
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(propiedadesProvider);
    final propiedades = state.propiedades;

    final lista = searchController.text.isEmpty ? propiedades : filtradas;

    bool isHost = role.toLowerCase() == "anfitrion";

    return Scaffold(
      backgroundColor: Colors.grey[100],

      body: state.loading
          ? const Center(child: CircularProgressIndicator())
          : _buildBody(lista, propiedades, isHost),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.blue,
        type: BottomNavigationBarType.fixed,
        onTap: (index) async {
          if (isHost && index == 2) {
            final result = await Navigator.pushNamed(
              context,
              "/crearPropiedad",
            );

            if (result == true) {
              await ref.read(propiedadesProvider.notifier).load();

              setState(() {
                filtradas = [];
                selectedIndex = 0;
              });
            }
            return;
          }

          setState(() => selectedIndex = index);

          if (index == 0) {
            ref.read(propiedadesProvider.notifier).load();
            setState(() {
              filtradas = [];
            });
          }
        },
        items: isHost
            ? const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.search),
                  label: "Explorar",
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.favorite_border),
                  label: "Favoritos",
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.add_circle, size: 35),
                  label: "Anunciar",
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.calendar_today),
                  label: "Reservas",
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  label: "Perfil",
                ),
              ]
            : const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.search),
                  label: "Explorar",
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.favorite_border),
                  label: "Favoritos",
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.calendar_today),
                  label: "Reservas",
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  label: "Perfil",
                ),
              ],
      ),
    );
  }

  Widget _explorarView(
    List<Map<String, dynamic>> lista,
    List<Map<String, dynamic>> propiedades,
  ) {
    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(propiedadesProvider.notifier).load();
      },
      child: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: TextField(
              controller: searchController,
              onChanged: (q) => buscar(q, propiedades),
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

          if (lista.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text("No hay propiedades"),
            )
          else
            ...lista.map((p) => propertyCard(p)).toList(),
        ],
      ),
    );
  }

  Widget _buildBody(
    List<Map<String, dynamic>> lista,
    List<Map<String, dynamic>> propiedades,
    bool isHost,
  ) {
    if (selectedIndex == 0) {
      return _explorarView(lista, propiedades);
    }

    if (selectedIndex == 1) {
      return const FavoritosScreen();
    }

    if (isHost) {
      if (selectedIndex == 3) {
        return const MisReservasScreen();
      }
      if (selectedIndex == 4) {
        return const PerfilScreen();
      }
    } else {
      if (selectedIndex == 2) {
        return const MisReservasScreen();
      }
      if (selectedIndex == 3) {
        return const PerfilScreen();
      }
    }

    return const SizedBox();
  }

  Widget propertyCard(Map<String, dynamic> p) {
    final esFavorito = p["esFavorito"] ?? false;

    final titulo = p["titulo"] ?? "";
    final direccion = p["direccion"] ?? "";
    final precio = p["precio"]?.toString() ?? "0";
    final imagen = p["imagen"] != null && p["imagen"].toString().isNotEmpty
        ? "${ApiService.baseUrl}/uploads/propiedades/${p["imagen"]}"
        : "https://via.placeholder.com/400";

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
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
                  errorBuilder: (_, __, ___) {
                    return Container(
                      height: 180,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image_not_supported),
                    );
                  },
                ),
              ),

              /// ❤️ FAVORITO
              Positioned(
                top: 10,
                right: 10,
                child: GestureDetector(
                  onTap: () async {
                    await ref
                        .read(propiedadesProvider.notifier)
                        .toggleFavorito(p["id"].toString());

                    setState(() {
                      p["esFavorito"] = !(p["esFavorito"] ?? false);
                    });
                  },
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(
                      esFavorito ? Icons.favorite : Icons.favorite_border,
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
                Text(direccion, style: TextStyle(color: Colors.grey[600])),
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
                            builder: (_) =>
                                DetalleAlojamientoScreen(propiedad: p),
                          ),
                        );

                        if (actualizado == true) {
                          ref.read(propiedadesProvider.notifier).load();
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
  }
}
