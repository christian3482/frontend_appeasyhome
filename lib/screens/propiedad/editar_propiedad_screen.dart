import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../services/api_service.dart';

class EditarPropiedadScreen extends StatefulWidget {
  final Map data;

  const EditarPropiedadScreen({super.key, required this.data});

  @override
  State<EditarPropiedadScreen> createState() => _EditarPropiedadScreenState();
}

class _EditarPropiedadScreenState extends State<EditarPropiedadScreen> {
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

    final data = widget.data;

    titulo = TextEditingController(text: data["titulo"] ?? "");
    descripcion = TextEditingController(text: data["descripcion"] ?? "");
    precio = TextEditingController(text: data["precio"]?.toString() ?? "");
    direccion = TextEditingController(text: data["direccion"] ?? "");

    ubicacion = LatLng(
      data["latitud"] ?? -12.0464,
      data["longitud"] ?? -77.0428,
    );
  }

  @override
  void dispose() {
    titulo.dispose();
    descripcion.dispose();
    precio.dispose();
    direccion.dispose();
    super.dispose();
  }

  /// 🚀 PUBLICAR
  Future<void> publicarPropiedad() async {
    if (titulo.text.isEmpty || precio.text.isEmpty || direccion.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Completa los campos")));
      return;
    }

    setState(() => loading = true);

    try {
      await ApiService.actualizarPropiedad( widget.data["id"].toString(), {
        "titulo": titulo.text,
        "descripcion": descripcion.text,
        "precio": double.tryParse(precio.text) ?? 0,
        "direccion": direccion.text,
        "latitud": ubicacion.latitude,
        "longitud": ubicacion.longitude,
        "publicado": true, // 🔥 CLAVE
      });

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Propiedad publicada 🚀")));

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    setState(() => loading = false);
  }

  /// INPUT BONITO
  Widget _input(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    TextInputType keyboard = TextInputType.text,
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
        keyboardType: keyboard,
        decoration: InputDecoration(hintText: label, border: InputBorder.none),
      ),
    );
  }

  /// 🖼 IMAGEN (SE MANTIENE COMO PEDISTE)
  Widget _imagen() {
    final imagen = widget.data["imagen"] != null
    ? "${ApiService.baseUrl}/uploads/propiedades/${widget.data["imagen"]}"
    : null;

    if (imagen != null && imagen.toString().isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Image.network(
          imagen,
          height: 200,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      );
    }

    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Center(child: Icon(Icons.image)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          "Editar propiedad",
          style: TextStyle(color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🖼 IMAGEN
            _imagen(),

            const SizedBox(height: 20),

            /// 📝 CAMPOS
            const Text("Título"),
            _input(titulo, "Título"),

            const SizedBox(height: 20),

            const Text("Descripción"),
            _input(descripcion, "Descripción", maxLines: 3),

            const SizedBox(height: 20),

            const Text("Precio"),
            _input(precio, "Precio", keyboard: TextInputType.number),

            const SizedBox(height: 20),

            const Text("Dirección"),
            _input(direccion, "Dirección"),

            const SizedBox(height: 20),

            /// 🗺 MAPA (IGUAL QUE CREAR)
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

            /// 🚀 BOTÓN PUBLICAR
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: loading ? null : publicarPropiedad,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00AEEF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Publicar propiedad",
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
