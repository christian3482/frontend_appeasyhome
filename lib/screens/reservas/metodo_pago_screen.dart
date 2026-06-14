import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'reserva_confirmada_screen.dart';

class MetodoPagoScreen extends StatefulWidget {
  final Map<String, dynamic> propiedad;
  final DateTime fechaInicio;
  final DateTime fechaFin;
  final double total;

  const MetodoPagoScreen({
    super.key,
    required this.propiedad,
    required this.fechaInicio,
    required this.fechaFin,
    required this.total,
  });

  @override
  State<MetodoPagoScreen> createState() => _MetodoPagoScreenState();
}

class _MetodoPagoScreenState extends State<MetodoPagoScreen> {
  String metodoSeleccionado = "credito";

  final TextEditingController nombreController = TextEditingController();
  final TextEditingController numeroController = TextEditingController();
  final TextEditingController expiracionController = TextEditingController();
  final TextEditingController cvvController = TextEditingController();

  bool loading = false;

  /// 🔥 NOCHES SEGURAS
  int get noches {
    final diff = widget.fechaFin.difference(widget.fechaInicio).inDays;
    return diff > 0 ? diff : 1;
  }

  @override
  Widget build(BuildContext context) {
    final titulo = widget.propiedad["titulo"] ?? "Sin título";
    final imagen =
        widget.propiedad["imagen"] != null &&
            widget.propiedad["imagen"].toString().isNotEmpty
        ? "${ApiService.baseUrl}/uploads/propiedades/${widget.propiedad["imagen"]}"
        : "";

    final total = widget.total;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Método de Pago"),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🏠 RESUMEN
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  /// TEXTO
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "RESUMEN DE RESERVA",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          titulo,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          "$noches noches • ${widget.fechaInicio.toString().split(" ")[0]}",
                          style: TextStyle(color: Colors.grey[600]),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          "S/ ${total.toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const Text(
                          "Total incl. tasas",
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 10),

                  /// IMAGEN
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: imagen.isNotEmpty
                        ? Image.network(
                            imagen,
                            width: 90,
                            height: 90,
                            fit: BoxFit.cover,

                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;

                              return Container(
                                width: 90,
                                height: 90,
                                color: Colors.grey[200],
                                child: const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            },

                            errorBuilder: (_, __, ___) {
                              return Container(
                                width: 90,
                                height: 90,
                                color: Colors.grey[300],
                                child: const Icon(Icons.broken_image),
                              );
                            },
                          )
                        : Container(
                            width: 90,
                            height: 90,
                            color: Colors.grey[300],
                            child: const Icon(Icons.image),
                          ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// 💳 METODOS
            const Text(
              "Seleccionar método",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                metodoCard("credito", Icons.credit_card, "Crédito"),
                const SizedBox(width: 10),
                metodoCard("debito", Icons.account_balance, "Débito"),
              ],
            ),

            const SizedBox(height: 20),

            /// 🧾 FORMULARIO
            const Text("Titular de la tarjeta"),
            campo(nombreController, "Nombre completo"),

            const SizedBox(height: 10),

            const Text("Número de tarjeta"),
            campo(numeroController, "0000 0000 0000 0000"),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Expiración"),
                      campo(expiracionController, "MM/YY"),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [const Text("CVV"), campo(cvvController, "123")],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            /// 💰 TOTAL
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Total a pagar"),
                Text(
                  "S/ ${total.toStringAsFixed(2)}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// 🔵 BOTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.lock),
                onPressed: loading ? null : validarYEnviar,
                label: Text(loading ? "Procesando..." : "Confirmar y pagar"),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🎴 TARJETA METODO
  Widget metodoCard(String tipo, IconData icon, String texto) {
    final seleccionado = metodoSeleccionado == tipo;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            metodoSeleccionado = tipo;
          });
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: seleccionado ? Colors.blue[50] : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: seleccionado ? Colors.blue : Colors.grey.shade300,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: seleccionado ? Colors.blue : Colors.grey),
              const SizedBox(height: 5),
              Text(texto),
            ],
          ),
        ),
      ),
    );
  }

  /// 🔤 INPUT
  Widget campo(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  /// 💾 ENVIAR
  void validarYEnviar() async {
    if (nombreController.text.isEmpty ||
        numeroController.text.isEmpty ||
        expiracionController.text.isEmpty ||
        cvvController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Completa todos los campos")),
      );
      return;
    }

    if (widget.propiedad["id"] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error: propiedad inválida")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      await ApiService.crearReserva({
        "propiedad_id": widget.propiedad["id"],
        "fecha_inicio": widget.fechaInicio.toIso8601String(),
        "fecha_fin": widget.fechaFin.toIso8601String(),
      });

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ReservaConfirmadaScreen()),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error al pagar: $e")));
    }

    setState(() => loading = false);
  }
}
