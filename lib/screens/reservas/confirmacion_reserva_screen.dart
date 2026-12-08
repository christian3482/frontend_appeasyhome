import 'package:flutter/material.dart';
import 'metodo_pago_screen.dart';
import '../../services/api_service.dart';

class ConfirmacionReservaScreen extends StatefulWidget {
  final Map<String, dynamic> propiedad;

  const ConfirmacionReservaScreen({super.key, required this.propiedad});

  @override
  State<ConfirmacionReservaScreen> createState() =>
      _ConfirmacionReservaScreenState();
}

class _ConfirmacionReservaScreenState extends State<ConfirmacionReservaScreen> {
  DateTime? fechaInicio;
  DateTime? fechaFin;
  int huespedes = 1;

  /// ✅ CALCULAR NOCHES
  /// ✅ CALCULAR NOCHES
  int get noches {
    if (fechaInicio == null || fechaFin == null) {
      return 0;
    }

    final diferencia = fechaFin!.difference(fechaInicio!).inDays;

    return diferencia <= 0 ? 0 : diferencia;
  }

  @override
  Widget build(BuildContext context) {
    final precio = double.tryParse(widget.propiedad["precio"].toString()) ?? 0;

    final titulo = widget.propiedad["titulo"] ?? "";
    final direccion = widget.propiedad["direccion"] ?? "";
    final imagen =
        widget.propiedad["imagen"] != null &&
            widget.propiedad["imagen"].toString().isNotEmpty
        ? "${ApiService.baseUrl}/uploads/propiedades/${widget.propiedad["imagen"]}"
        : "https://via.placeholder.com/400";

    /// 💰 CÁLCULOS
    double subtotal = noches * precio;

    double extraHuesped = huespedes * 10.0;

    double limpieza = 50;

    double comision = (noches > 0) ? (subtotal + extraHuesped) * 0.00325 : 0;

    double total = subtotal + extraHuesped + limpieza + comision;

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
            /// 🏠 CARD
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Image.network(
                    imagen,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox(
                        height: 160,
                        child: Icon(Icons.image, size: 80),
                      );
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          titulo,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          direccion,
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// 📅 FECHAS
            sectionTitle("Detalles de tu viaje"),

            itemEditable(
              "Fechas",
              fechaInicio == null || fechaFin == null
                  ? "Seleccionar fechas"
                  : "${fechaInicio!.toString().split(" ")[0]} - ${fechaFin!.toString().split(" ")[0]}",
              onTap: seleccionarFechas,
            ),

            /// 👥 HUESPEDES
            itemEditable(
              "Huéspedes",
              "$huespedes personas",
              onTap: seleccionarHuespedes,
            ),

            const SizedBox(height: 20),

            /// 💰 RESUMEN
            sectionTitle("Resumen de pago"),

            priceRow("S/ $precio x $noches noches", subtotal),
            priceRow("Huéspedes", extraHuesped),
            priceRow("Limpieza", limpieza),
            priceRow("Comisión", comision),

            const Divider(),

            priceRow("TOTAL", total, isTotal: true),

            const SizedBox(height: 20),

            /// 🔵 BOTÓN
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  /// 🔥 VALIDAR FECHAS
                  if (fechaInicio == null || fechaFin == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Selecciona las fechas")),
                    );

                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MetodoPagoScreen(
                        propiedad: widget.propiedad,
                        fechaInicio: fechaInicio!,
                        fechaFin: fechaFin!,
                        total: total,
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

  /// ✅ SELECCIONAR FECHAS (CORREGIDO)
  Future<void> seleccionarFechas() async {
    final inicio = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (inicio == null) return;

    final fin = await showDatePicker(
      context: context,
      initialDate: inicio.add(const Duration(days: 1)),
      firstDate: inicio.add(const Duration(days: 1)),
      lastDate: DateTime(2030),
    );

    if (fin == null) return;

    /// 🔥 VALIDAR API
    final disponible = await ApiService.verificarDisponibilidad(
      propiedadId: widget.propiedad["id"].toString(),
      inicio: inicio,
      fin: fin,
    );

    if (!disponible) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ No disponible en esas fechas")),
      );
      return;
    }

    setState(() {
      fechaInicio = inicio;
      fechaFin = fin;
    });
  }

  /// ✅ SELECCIONAR HUESPEDES
  void seleccionarHuespedes() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        int temp = huespedes;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 20),
                const Text("Selecciona huéspedes"),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () {
                        if (temp > 1) {
                          setModalState(() => temp--);
                        }
                      },
                      icon: const Icon(Icons.remove),
                    ),

                    Text("$temp", style: const TextStyle(fontSize: 18)),

                    IconButton(
                      onPressed: () {
                        setModalState(() => temp++);
                      },
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),

                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      huespedes = temp;
                    });
                    Navigator.pop(context);
                  },
                  child: const Text("Guardar"),
                ),

                const SizedBox(height: 20),
              ],
            );
          },
        );
      },
    );
  }

  Widget sectionTitle(String text) => Align(
    alignment: Alignment.centerLeft,
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
  );

  Widget itemEditable(
    String titulo,
    String valor, {
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("$titulo\n$valor"),
          TextButton(onPressed: onTap, child: const Text("Editar")),
        ],
      ),
    );
  }

  Widget priceRow(String text, double value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            text,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            "S/ ${value.toStringAsFixed(2)}",
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
