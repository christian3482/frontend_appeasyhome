import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../services/api_service.dart';
import '../reservas/confirmacion_reserva_screen.dart';

class DetalleAlojamientoScreen extends StatelessWidget {
  final Map<String, dynamic> propiedad;

  const DetalleAlojamientoScreen({super.key, required this.propiedad});

  @override
  Widget build(BuildContext context) {
    final titulo = propiedad["titulo"] ?? "";
    final descripcion = propiedad["descripcion"] ?? "";
    final direccion = propiedad["direccion"] ?? "";
    final precio = propiedad["precio"]?.toString() ?? "0";
    
    final imagen = propiedad["imagen"] != null &&
        propiedad["imagen"].toString().isNotEmpty
    ? "${ApiService.baseUrl}/uploads/propiedades/${propiedad["imagen"]}"
    : "https://via.placeholder.com/400";

    final lat = propiedad["latitud"] ?? -12.0464;
    final lng = propiedad["longitud"] ?? -77.0428;

    final ubicacion = LatLng(lat, lng);

    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: const BackButton(color: Colors.black),
        title: const Text(
          "Detalle del alojamiento",
          style: TextStyle(color: Colors.black),
        ),
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🖼 IMAGEN
            Image.network(
              imagen,
              width: double.infinity,
              height: 220,
              fit: BoxFit.cover,
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// 🏠 TÍTULO
                  Text(
                    titulo,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  /// 📍 DIRECCIÓN
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 16,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          direccion,
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  /// 💰 PRECIO
                  Text(
                    "S/ $precio / noche",
                    style: const TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// 📄 DESCRIPCIÓN
                  const Text(
                    "Sobre este lugar",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    descripcion.isNotEmpty
                        ? descripcion
                        : "Sin descripción disponible",
                  ),

                  const SizedBox(height: 25),

                  /// 🧩 SERVICIOS
                  const Text(
                    "Servicios incluidos",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),

                  const SizedBox(height: 15),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 3,
                    children: [
                      servicio(Icons.wifi, "WiFi"),
                      servicio(Icons.pool, "Piscina"),
                      servicio(Icons.ac_unit, "Aire acondicionado"),
                      servicio(Icons.kitchen, "Cocina"),
                    ],
                  ),

                  const SizedBox(height: 25),

                  /// 🗺 UBICACIÓN
                  const Text(
                    "Ubicación",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),

                  const SizedBox(height: 10),

                  SizedBox(
                    height: 220,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: ubicacion,
                          zoom: 14,
                        ),

                        markers: {
                          Marker(
                            markerId: const MarkerId("ubicacion"),
                            position: ubicacion,
                          ),
                        },

                        zoomControlsEnabled: true,
                        myLocationButtonEnabled: false,
                        myLocationEnabled: false,

                        scrollGesturesEnabled: true,
                        zoomGesturesEnabled: true,
                        rotateGesturesEnabled: true,
                        tiltGesturesEnabled: true,
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// 🔵 BOTÓN RESERVAR
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ConfirmacionReservaScreen(propiedad: propiedad),
                          ),
                        ).then((_) {
                          Navigator.pop(context, true);
                        });
                      },
                      child: const Text("Reservar"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔧 WIDGET SERVICIO
  Widget servicio(IconData icon, String texto) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
