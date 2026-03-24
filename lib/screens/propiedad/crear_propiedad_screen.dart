import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../services/api_service.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'preview_imagen_screen.dart';
import 'image_picker_helper.dart';
import 'mi_propiedad_screen.dart';

class CrearPropiedadScreen extends StatefulWidget {
  final Map<String, dynamic>? propiedad;
  final bool modoEdicion;
  

  const CrearPropiedadScreen({
    super.key,
    this.propiedad,
    this.modoEdicion = true,
  });

  @override
  State<CrearPropiedadScreen> createState() => _CrearPropiedadScreenState();
}

class _CrearPropiedadScreenState extends State<CrearPropiedadScreen> {
  late bool editando;
  
  String userId = "";
  List<XFile> images = [];
  bool tienePropiedades = false;

  LatLng ubicacion = LatLng(-12.0464, -77.0428);

  final MapController mapController = MapController();

  final tituloController = TextEditingController();
  final descripcionController = TextEditingController();
  final precioController = TextEditingController();
  final direccionController = TextEditingController();

  bool loading = false;

  @override
  void initState() {
    super.initState();
    cargarUserId();

    /// 🔥 CORREGIDO
    editando = widget.modoEdicion;

    verificarPropiedades();

    if (widget.propiedad != null) {
      final p = widget.propiedad!;

      tituloController.text = p["titulo"] ?? "";
      descripcionController.text = p["descripcion"] ?? "";
      precioController.text = p["precio"]?.toString() ?? "";
      direccionController.text = p["direccion"] ?? "";

      ubicacion = LatLng(p["latitud"] ?? -12.0464, p["longitud"] ?? -77.0428);
    }
  }

  Future<void> buscarDireccion(String direccion) async {
    try {
      final url =
          "https://nominatim.openstreetmap.org/search?q=$direccion&format=json&limit=1";

      final response = await http.get(
        Uri.parse(url),
        headers: {"User-Agent": "flutter-app"},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data.isNotEmpty) {
          final lat = double.parse(data[0]["lat"]);
          final lon = double.parse(data[0]["lon"]);

          final nuevaUbicacion = LatLng(lat, lon);

          setState(() {
            ubicacion = nuevaUbicacion;
          });

          // 🔥 SOLUCIÓN REAL
          WidgetsBinding.instance.addPostFrameCallback((_) {
            mapController.move(nuevaUbicacion, 15);
          });
        }
      }
    } catch (e) {
      print("Error geocoding: $e");
    }
  }

  Future<void> verificarPropiedades() async {
    try {
      final data = await ApiService.getMisPropiedades();

      if (!mounted) return;

      setState(() {
        tienePropiedades = data.isNotEmpty;
      });
    } catch (e) {
      print("Error verificando propiedades: $e");
    }
  }

  /// 📸 IMAGEN
  Future<void> pickImage() async {
    final picked = await ImagePickerHelper.seleccionarImagen(context);

    if (picked == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PreviewImagenPropiedadScreen(
          image: picked,
          onConfirm: (img) {
            setState(() {
              images.add(img);
            });
          },
        ),
      ),
    );
  }

  Future<void> cargarUserId() async {
  final prefs = await SharedPreferences.getInstance();
  setState(() {
    userId = prefs.getString("userId") ?? "";
  });
}

  /// ☁️ SUBIR
  Future<String?> subirImagen(XFile img) async {
    try {
      final fileName = "${DateTime.now().millisecondsSinceEpoch}.jpg";
      final bytes = await img.readAsBytes();

      await Supabase.instance.client.storage
          .from('propiedades')
          .uploadBinary(
            fileName,
            bytes,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
            ),
          );

      return Supabase.instance.client.storage
          .from('propiedades')
          .getPublicUrl(fileName);
    } catch (e) {
      return null;
    }
  }

  /// 💾 GUARDAR
  Future<void> guardarPropiedad() async {
    if (tituloController.text.isEmpty ||
        precioController.text.isEmpty ||
        direccionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Completa los campos obligatorios")),
      );
      return;
    }

    setState(() => loading = true);

    double precio = double.tryParse(precioController.text) ?? 0;

    try {
      String? imageUrl;

      if (images.isNotEmpty) {
        imageUrl = await subirImagen(images.first);
      }

      final data = {
        "titulo": tituloController.text,
        "descripcion": descripcionController.text,
        "precio": precio,
        "direccion": direccionController.text,
        "latitud": ubicacion.latitude,
        "longitud": ubicacion.longitude,
        if (imageUrl != null) "imagen": imageUrl,
      };

      if (widget.propiedad == null) {
        data["publicado"] = false;
        await ApiService.crearPropiedad(data);
      } else {
        await ApiService.actualizarPropiedad(widget.propiedad!["id"], data);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.propiedad == null
                ? "Propiedad creada ✅"
                : "Propiedad actualizada ✏️",
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    setState(() => loading = false);
  }

  /// INPUT
  Widget _input(
    TextEditingController controller,
    String hint, {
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
        enabled: editando,
        decoration: const InputDecoration(border: InputBorder.none),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: const BackButton(color: Colors.black),
        title: const Text("Propiedad", style: TextStyle(color: Colors.black)),

        actions: [
          if (editando) // ✅ SOLO cuando estás creando/editando
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MisPropiedadesScreen(),
                    ),
                  );
                },
                child: const Text(
                  "Editar",
                  style: TextStyle(color: Colors.blue),
                ),
              ),
            ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Fotos de la propiedad",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                GestureDetector(
                  onTap: editando ? pickImage : null,
                  child: Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.camera_alt, size: 28),
                        SizedBox(height: 5),
                        Text("Añadir", style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                ...images.map((img) {
                  return Stack(
                    children: [
                      Container(
                        margin: const EdgeInsets.only(right: 10),
                        width: 110,
                        height: 110,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: kIsWeb
                              ? Image.network(img.path, fit: BoxFit.cover)
                              : Image.file(File(img.path), fit: BoxFit.cover),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),

            const SizedBox(height: 20),

            const Text("Título"),
            _input(tituloController, ""),

            const SizedBox(height: 20),

            const Text("Descripción"),
            _input(descripcionController, "", maxLines: 3),

            const SizedBox(height: 20),

            const Text("Precio"),
            _input(precioController, "", keyboard: TextInputType.number),

            const SizedBox(height: 20),

            const Text("Dirección"),

            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: direccionController,
                      enabled: editando,
                      decoration: const InputDecoration(
                        hintText: "Escribe dirección",
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: () {
                      buscarDireccion(direccionController.text);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            SizedBox(
              height: 180,
              child: FlutterMap(
                mapController: mapController,
                options: MapOptions(
                  initialCenter: ubicacion,
                  initialZoom: 14,
                  onTap: (_, point) {
                    if (!editando) return;
                    setState(() {
                      ubicacion = point;
                    });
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
                        child: const Icon(Icons.location_on, color: Colors.red),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            if (editando)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading ? null : guardarPropiedad,
                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          widget.propiedad == null
                              ? "Crear Propiedad"
                              : "Guardar cambios",
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
