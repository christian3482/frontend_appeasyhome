import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/api_service.dart';
import '../perfil/editar_campo_screen.dart';

class ConfiguracionScreen extends StatefulWidget {
  const ConfiguracionScreen({super.key});

  @override
  State<ConfiguracionScreen> createState() => _ConfiguracionScreenState();
}

class _ConfiguracionScreenState extends State<ConfiguracionScreen> {
  String userId = "";

  String nombre = "";
  String telefono = "";
  String email = "";
  String direccion = "";

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final prefs = await SharedPreferences.getInstance();

    userId = prefs.getString("userId") ?? "";

    var user = await ApiService.getUser(userId);

    setState(() {
      nombre = user["nombre"] ?? "";
      telefono = user["telefono"] ?? "";
      email = user["email"] ?? "";
      direccion = user["direccion"] ?? "";

      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,

      appBar: AppBar(title: const Text("Información personal")),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    itemInfo(
                      titulo: "Nombre legal",
                      valor: nombre,
                      campo: "nombre",
                    ),

                    itemInfo(
                      titulo: "Número telefónico",
                      valor: telefono,
                      campo: "telefono",
                    ),

                    itemInfo(
                      titulo: "Correo electrónico",
                      valor: email,
                      campo: "email",
                    ),

                    itemInfo(
                      titulo: "Dirección residencial",
                      valor: direccion,
                      campo: "direccion",
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget itemInfo({
    required String titulo,
    required String valor,
    required String campo,
  }) {
    bool tieneDato = valor.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),

        const SizedBox(height: 8),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                tieneDato ? valor : "No agregado",
                style: const TextStyle(fontSize: 16),
              ),
            ),

            const SizedBox(width: 10),

            GestureDetector(
              onTap: () async {
                var result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        EditarCampoScreen(titulo: titulo, valor: valor),
                  ),
                );

                if (result != null) {
                  Map<String, dynamic> datos = {};

                  datos[campo] = result;

                  print("ENVIANDO: $datos");

                  await ApiService.updateUser(userId, datos);

                  await loadUser();
                }
              },

              child: Text(
                tieneDato ? "Editar" : "Agregar",
                style: const TextStyle(
                  decoration: TextDecoration.underline,
                  color: Colors.blue,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 15),

        const Divider(),

        const SizedBox(height: 15),
      ],
    );
  }
}
