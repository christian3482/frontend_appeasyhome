import 'package:flutter/material.dart';
import 'mis_reservas_screen.dart';

class ReservaConfirmadaScreen extends StatelessWidget {
  const ReservaConfirmadaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 100),

              const SizedBox(height: 20),

              const Text(
                "Reserva confirmada 🎉",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              const Text("Tu reserva se realizó con éxito"),

              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MisReservasScreen(),
                    ),
                  );
                },
                child: const Text("Ver mis reservas"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}