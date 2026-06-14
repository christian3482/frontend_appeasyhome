import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../services/api_service.dart';

class DetallePropiedadScreen extends StatefulWidget {
  final Map<String, dynamic> propiedad;

  const DetallePropiedadScreen({super.key, required this.propiedad});

  @override
  State<DetallePropiedadScreen> createState() => _DetallePropiedadScreenState();
}

class _DetallePropiedadScreenState extends State<DetallePropiedadScreen> {
  late TextEditingController titulo;
  late TextEditingController descripcion;
  late TextEditingController precio;
  late TextEditingController direccion;

  LatLng ubicacion = const LatLng(-12.0464, -77.0428);
  GoogleMapController? mapController;

  bool loading = false;

  @override
  void initState() {
    super.initState();

    final p = widget.propiedad;

    titulo = TextEditingController(text: p["titulo"]);
    descripcion = TextEditingController(text: p["descripcion"]);
    precio = TextEditingController(text: p["precio"].toString());
    direccion = TextEditingController(text: p["direccion"]);

    ubicacion = LatLng(p["latitud"] ?? -12.0464, p["longitud"] ?? -77.0428);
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

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Propiedad publicada ✅")));

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    setState(() => loading = false);
  }

  Widget input(
    TextEditingController controller, {
    int maxLines = 1,
    TextInputType type = TextInputType.text,
  }) {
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
                  "${ApiService.baseUrl}/uploads/propiedades/${widget.propiedad["imagen"]}",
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
              height: 250,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: ubicacion,
                    zoom: 14,
                  ),

                  onMapCreated: (GoogleMapController controller) {
                    mapController = controller;
                  },

                  onTap: (LatLng point) {
                    setState(() {
                      ubicacion = point;
                    });

                    mapController?.animateCamera(CameraUpdate.newLatLng(point));
                  },

                  markers: {
                    Marker(
                      markerId: const MarkerId("ubicacion"),
                      position: ubicacion,
                    ),
                  },

                  myLocationEnabled: false,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: true,
                ),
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
