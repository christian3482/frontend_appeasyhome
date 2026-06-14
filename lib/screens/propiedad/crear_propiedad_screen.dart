import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../services/api_service.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'preview_imagen_screen.dart';
import 'image_picker_helper.dart';
import 'mi_propiedad_screen.dart';

const String googleApiKey = "AIzaSyBFdkgzDdNaKyWlouLT3abwhZORcQosbkk";

class CrearPropiedadScreen extends StatefulWidget {
  final Map<String, dynamic>? propiedad;
  final bool modoEdicion;

  const CrearPropiedadScreen({
    super.key,
    this.propiedad,
    this.modoEdicion = true,
  });

  @override
  State<CrearPropiedadScreen> createState() => CrearPropiedadScreenState();
}

class CrearPropiedadScreenState extends State<CrearPropiedadScreen> {
  late bool editando;

  String userId = "";
  List<XFile> images = [];
  bool tienePropiedades = false;
  String? imagenExistente;

  LatLng ubicacion = const LatLng(-12.0464, -77.0428);

  GoogleMapController? mapController;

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

      imagenExistente = p["imagen"];
    }
  }

  Future<void> buscarDireccion(String direccion) async {
    try {
      final url =
          "https://maps.googleapis.com/maps/api/geocode/json"
          "?address=${Uri.encodeComponent(direccion)}"
          "&key=$googleApiKey";

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["results"].isNotEmpty) {
          final location = data["results"][0]["geometry"]["location"];

          final double lat = location["lat"].toDouble();
          final double lng = location["lng"].toDouble();

          final nuevaUbicacion = LatLng(lat, lng);

          setState(() {
            ubicacion = nuevaUbicacion;
          });

          mapController?.animateCamera(
            CameraUpdate.newLatLngZoom(nuevaUbicacion, 15),
          );
        }
      }
    } catch (e) {
      print("Error buscando dirección: $e");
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
            print("IMAGES LENGTH: ${images.length}");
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
      return await ApiService.subirImagenPropiedad(File(img.path));
    } catch (e) {
      print("ERROR REAL SUBIENDO:");
      print(e.toString());

      rethrow;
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

    // 🔥 VALIDAR IMAGEN SOLO EN CREACIÓN
    if (widget.propiedad == null && images.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Debes seleccionar una imagen")),
      );
      return;
    }

    setState(() => loading = true);

    double precio = double.tryParse(precioController.text) ?? 0;

    try {
      String? imageUrl;

      // 🔥 SUBIR SOLO AQUÍ (cuando guardas)
      if (images.isNotEmpty) {
        print("SUBIENDO IMAGEN...");
        imageUrl = await subirImagen(images.first);
        print("IMAGE URL FINAL: $imageUrl");

        if (imageUrl == null) {
          throw Exception("Error al subir la imagen");
        }
      }

      final Map<String, dynamic> data = {
        "usuario_id": userId,
        "titulo": tituloController.text,
        "descripcion": descripcionController.text,
        "precio": precio,
        "direccion": direccionController.text,
        "latitud": ubicacion.latitude,
        "longitud": ubicacion.longitude,
      };

      /// 🆕 CREAR
      if (widget.propiedad == null) {
        data["imagen"] = imageUrl; // ✅ ahora seguro NO es null
        data["publicado"] = false;

        await ApiService.crearPropiedad(data);
      }
      /// ✏️ EDITAR
      else {
        if (imageUrl != null) {
          data["imagen"] = imageUrl; // nueva imagen
        }

        if (images.isEmpty && imagenExistente == null) {
          data["imagen"] = null; // eliminar imagen
        }

        await ApiService.actualizarPropiedad(widget.propiedad!["id"], data);
      }

      print("DATA ENVIADA: $data");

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

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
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
          if (editando)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: TextButton(
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MisPropiedadesScreen(),
                    ),
                  );

                  if (result == true) {
                    Navigator.pop(context, true);
                  }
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
                /// 📸 BOTÓN AÑADIR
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

                /// 🖼️ IMAGEN EXISTENTE (SI NO HAY NUEVAS)
                if (imagenExistente != null && images.isEmpty)
                  Stack(
                    children: [
                      Container(
                        margin: const EdgeInsets.only(right: 10),
                        width: 110,
                        height: 110,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            imagenExistente!,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return Container(
                                color: Colors.grey[200],
                                child: const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            },
                            errorBuilder: (_, __, ___) => Container(
                              color: Colors.grey[300],
                              child: const Icon(Icons.image_not_supported),
                            ),
                          ),
                        ),
                      ),

                      /// ❌ ELIMINAR IMAGEN EXISTENTE
                      if (editando)
                        Positioned(
                          top: 5,
                          right: 5,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                imagenExistente = null;
                              });
                            },
                            child: const CircleAvatar(
                              radius: 12,
                              backgroundColor: Colors.red,
                              child: Icon(
                                Icons.close,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),

                /// 🆕 IMÁGENES NUEVAS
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

                      Positioned(
                        top: 5,
                        right: 5,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              images.remove(img);
                            });
                          },
                          child: const CircleAvatar(
                            radius: 12,
                            backgroundColor: Colors.red,
                            child: Icon(
                              Icons.close,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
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
              height: 250,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: ubicacion,
                    zoom: 14,
                  ),

                  onMapCreated: (controller) {
                    mapController = controller;
                  },

                  onTap: (LatLng point) {
                    if (!editando) return;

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

                  myLocationEnabled: true,
                  zoomControlsEnabled: true,
                  myLocationButtonEnabled: true,
                ),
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
