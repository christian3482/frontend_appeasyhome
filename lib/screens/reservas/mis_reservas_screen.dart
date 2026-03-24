import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class MisReservasScreen extends StatefulWidget {
  const MisReservasScreen({super.key});

  @override
  State<MisReservasScreen> createState() => _MisReservasScreenState();
}

class _MisReservasScreenState extends State<MisReservasScreen> {
  List reservas = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadReservas();
  }

  Future<void> loadReservas() async {
    try {
      final data = await ApiService.getMisReservas();

      setState(() {
        reservas = data;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mis reservas")),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : reservas.isEmpty
              ? const Center(child: Text("No tienes reservas"))
              : ListView.builder(
                  itemCount: reservas.length,
                  itemBuilder: (context, index) {
                    final r = reservas[index];

                    return ListTile(
                      title: Text(r["propiedad"]?["titulo"] ?? "Sin título"),
                      subtitle: Text(
                        "${r["fecha_inicio"]} - ${r["fecha_fin"]}",
                      ),
                    );
                  },
                ),
    );
  }
}