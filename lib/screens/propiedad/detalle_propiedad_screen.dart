import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../services/api_service.dart';

class DetallePropiedadScreen extends StatefulWidget {
  final Map<String, dynamic> propiedad;

  const DetallePropiedadScreen({super.key, required this.propiedad});

  @override
  State<DetallePropiedadScreen> createState() =>
      _DetallePropiedadScreenState();
}

class _DetallePropiedadScreenState extends State<DetallePropiedadScreen> {
  late TextEditingController titulo;
  late TextEditingController descripcion;
  late TextEditingController precio;
  late TextEditingController direccion;

  LatLng ubicacion = LatLng(-12.0464, -77.0428);

  bool loading = false;

  @override
  void initState() {
    super.initState();

    final p = widget.propiedad;

    titulo = TextEditingController(text: p["titulo"]);
    descripcion = TextEditingController(text: p["descripcion"]);
    precio = TextEditingController(text: p["precio"].toString());
    direccion = TextEditingController(text: p["direccion"]);

    ubicacion = LatLng(
      p["latitud"] ?? -12.0464,
      p["longitud"] ?? -77.0428,
    );
  }

  Future<void> publicar() async {
    setState(() => loading = true);

    try {
      await ApiService.actualizarPropiedad(widget.propiedad["id"], {
        "titulo": titulo.text,
        "descripcion": descripcion.text,
        "precio": double.tryParse(precio.text) ?? 0,
        "direccion": direccion.text,
        "latitud": ubicacion.latitude,
        "longitud": ubicacion.longitude,
        "publicado": true,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Propiedad publicada ✅")),
      );

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() => loading = false);
  }

  Widget input(TextEditingController controller,
      {int maxLines = 1, TextInputType type = TextInputType.text}) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: type,
        decoration: const InputDecoration(border: InputBorder.none),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      /// ❌ SIN BOTÓN EDITAR
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: const BackButton(color: Colors.black),
        title: const Text("Propiedad", style: TextStyle(color: Colors.black)),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// 🖼 IMAGEN
            if (widget.propiedad["imagen"] != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  widget.propiedad["imagen"],
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                ),
              ),

            const SizedBox(height: 20),

            const Text("Título"),
            input(titulo),

            const SizedBox(height: 20),

            const Text("Descripción"),
            input(descripcion, maxLines: 3),

            const SizedBox(height: 20),

            const Text("Precio"),
            input(precio, type: TextInputType.number),

            const SizedBox(height: 20),

            const Text("Dirección"),
            input(direccion),

            const SizedBox(height: 20),

            /// 🗺 MAPA
            SizedBox(
              height: 180,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: ubicacion,
                  initialZoom: 14,
                  onTap: (_, point) {
                    setState(() => ubicacion = point);
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: ubicacion,
                        width: 40,
                        height: 40,
                        child: const Icon(Icons.location_on,
                            color: Colors.red),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            /// 🔥 BOTÓN PUBLICAR (EL ÚNICO AQUÍ)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : publicar,
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Publicar propiedad"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}