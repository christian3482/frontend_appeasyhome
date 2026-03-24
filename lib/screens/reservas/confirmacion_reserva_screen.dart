import 'package:flutter/material.dart';
import 'metodo_pago_screen.dart';
import '../../services/api_service.dart';

class ConfirmacionReservaScreen extends StatefulWidget {
  final Map<String, dynamic> propiedad;

  const ConfirmacionReservaScreen({
    super.key,
    required this.propiedad,
  });

  @override
  State<ConfirmacionReservaScreen> createState() =>
      _ConfirmacionReservaScreenState();
}

class _ConfirmacionReservaScreenState
    extends State<ConfirmacionReservaScreen> {
  DateTime? fechaInicio;
  DateTime? fechaFin;

  /// 🔥 NOCHES SEGURAS
  int get noches {
    if (fechaInicio == null || fechaFin == null) return 0;
    final diff = fechaFin!.difference(fechaInicio!).inDays;
    return diff > 0 ? diff : 0;
  }

  @override
  Widget build(BuildContext context) {
    final precio =
        double.tryParse(widget.propiedad["precio"].toString()) ?? 0;

    final titulo = widget.propiedad["titulo"] ?? "";
    final direccion = widget.propiedad["direccion"] ?? "";
    final imagen = widget.propiedad["imagen"] ?? "";

    double subtotal = noches * precio;
    double limpieza = 50;
    double comision = subtotal * 0.1;
    double total = subtotal + limpieza + comision;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          "Confirmación de Reserva",
          style: TextStyle(color: Colors.black),
        ),
        leading: const BackButton(color: Colors.black),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            /// 🏠 CARD PROPIEDAD
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    child: Image.network(
                      imagen,
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          titulo,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          direccion,
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// 📅 FECHAS
            sectionTitle("Detalles de tu viaje"),
            const SizedBox(height: 10),

            fechaItem(
              "Fechas",
              fechaInicio == null || fechaFin == null
                  ? "Seleccionar fechas"
                  : "${fechaInicio!.toString().split(" ")[0]} - ${fechaFin!.toString().split(" ")[0]}",
              onTap: () async {
                try {
                  final inicio = await showDatePicker(
                    context: context,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2030),
                  );

                  if (inicio != null) {
                    final fin = await showDatePicker(
                      context: context,
                      firstDate: inicio,
                      lastDate: DateTime(2030),
                    );

                    if (fin != null) {
                      /// 🔥 VALIDAR DISPONIBILIDAD
                      final disponible =
                          await ApiService.verificarDisponibilidad(
                        propiedadId: widget.propiedad["id"],
                        inicio: inicio,
                        fin: fin,
                      );

                      if (!disponible) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content:
                                Text("❌ No disponible en esas fechas"),
                          ),
                        );
                        return;
                      }

                      /// ✅ GUARDAR FECHAS
                      setState(() {
                        fechaInicio = inicio;
                        fechaFin = fin;
                      });
                    }
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Error: $e")),
                  );
                }
              },
            ),

            const SizedBox(height: 20),

            /// 💰 RESUMEN
            sectionTitle("Resumen de pago"),
            const SizedBox(height: 10),

            priceRow("S/ $precio x $noches noches", subtotal),
            priceRow("Limpieza", limpieza),
            priceRow("Comisión", comision),

            const Divider(height: 25),

            priceRow("TOTAL", total, isTotal: true),

            const SizedBox(height: 20),

            /// ℹ️ INFO
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                "Cancelación gratuita antes de 24h. Después no es reembolsable.",
                style: TextStyle(fontSize: 12),
              ),
            ),

            const SizedBox(height: 30),

            /// 🔵 BOTÓN
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                onPressed: (fechaInicio == null || fechaFin == null)
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MetodoPagoScreen(
                              propiedad: widget.propiedad,
                              fechaInicio: fechaInicio!,
                              fechaFin: fechaFin!,
                            ),
                          ),
                        );
                      },
                child: const Text("Confirmar y pagar"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔹 TITULO
  Widget sectionTitle(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(
            fontWeight: FontWeight.bold, fontSize: 16),
      ),
    );
  }

  /// 🔹 ITEM FECHA
  Widget fechaItem(String titulo, String valor,
      {required VoidCallback onTap}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
        children: [
          Text("$titulo\n$valor"),
          TextButton(
            onPressed: onTap,
            child: const Text("Editar"),
          ),
        ],
      ),
    );
  }

  /// 🔹 FILA PRECIO
  Widget priceRow(String text, double value,
      {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
        children: [
          Text(
            text,
            style: TextStyle(
              fontWeight: isTotal
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
          Text(
            "S/ ${value.toStringAsFixed(2)}",
            style: TextStyle(
              fontWeight: isTotal
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}