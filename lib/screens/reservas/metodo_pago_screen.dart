import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'reserva_confirmada_screen.dart'; 

class MetodoPagoScreen extends StatelessWidget {
  final Map<String, dynamic> propiedad;
  final DateTime fechaInicio;
  final DateTime fechaFin;

  const MetodoPagoScreen({
    super.key,
    required this.propiedad,
    required this.fechaInicio,
    required this.fechaFin,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Método de pago")),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "Selecciona método de pago",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            ListTile(
              leading: const Icon(Icons.credit_card),
              title: const Text("Tarjeta"),
              onTap: () {},
            ),

            const Spacer(),

            ElevatedButton(
              onPressed: () async {
                /// 🔥 CREAR RESERVA
                await ApiService.crearReserva({
                  "propiedad_id": propiedad["id"],
                  "fecha_inicio": fechaInicio.toIso8601String(),
                  "fecha_fin": fechaFin.toIso8601String(),
                });

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReservaConfirmadaScreen(),
                  ),
                );
              },
              child: const Text("Pagar"),
            ),
          ],
        ),
      ),
    );
  }
}