import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/orden_provider.dart';
import '../../providers/gps_provider.dart';
import '../../models/orden.dart';

class CapturaMedidorScreen extends StatefulWidget {
  const CapturaMedidorScreen({super.key});

  @override
  State<CapturaMedidorScreen> createState() => _CapturaMedidorScreenState();
}

class _CapturaMedidorScreenState extends State<CapturaMedidorScreen> {
  final _form = GlobalKey<FormState>();
  final _numMedidorNuevoCtrl = TextEditingController();
  final _codMedidorNuevoCtrl = TextEditingController();
  final _lecturaCtrl = TextEditingController();
  final _observacionesCtrl = TextEditingController();
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final orden = context.read<OrdenProvider>().ordenActual;
    if (orden != null) {
      _numMedidorNuevoCtrl.text = orden.numeroMedidorNuevo ?? '';
      _codMedidorNuevoCtrl.text = orden.codigoMedidorNuevo ?? '';
      _lecturaCtrl.text = orden.lecturaActual?.toString() ?? '';
      _observacionesCtrl.text = orden.observaciones ?? '';
    }
  }

  @override
  void dispose() {
    _numMedidorNuevoCtrl.dispose();
    _codMedidorNuevoCtrl.dispose();
    _lecturaCtrl.dispose();
    _observacionesCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _guardando = true);
    final prov = context.read<OrdenProvider>();
    final gps = context.read<GpsProvider>();
    final orden = prov.ordenActual!;

    orden.numeroMedidorNuevo = _numMedidorNuevoCtrl.text.trim();
    orden.codigoMedidorNuevo = _codMedidorNuevoCtrl.text.trim();
    orden.lecturaActual = double.tryParse(_lecturaCtrl.text.trim());
    orden.observaciones = _observacionesCtrl.text.trim();
    orden.gpsLatitud = gps.latitud;
    orden.gpsLongitud = gps.longitud;
    orden.gpsPrecision = gps.precision;
    orden.gpsFechaHora = DateTime.now();

    if (orden.estado == EstadoOrden.pendiente) {
      orden.estado = EstadoOrden.enProceso;
      orden.fechaHoraInicio = DateTime.now();
    }

    await prov.actualizarOrden(orden);
    setState(() => _guardando = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Datos del medidor guardados correctamente.'),
          backgroundColor: Colors.green,
        ),
      );
      context.go('/ordenes/${orden.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final orden = context.watch<OrdenProvider>().ordenActual;
    final gps = context.watch<GpsProvider>();

    if (orden == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Datos del Medidor'),
        leading: BackButton(
            onPressed: () => context.go('/ordenes/${orden.id}')),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Datos actuales (solo lectura)
            _tarjetaInfo('MEDIDOR ACTUAL', [
              _filaDato('No. Serie', orden.numeroMedidor),
              _filaDato('Tipo', orden.tipoMedidor),
              _filaDato('Lectura Anterior',
                  orden.lecturaAnterior.toStringAsFixed(1)),
              _filaDato('Codigo', orden.codigoMedidor),
            ]),
            const SizedBox(height: 20),

            // GPS indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: gps.tieneGpsPreciso
                    ? Colors.green.shade50
                    : Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: gps.tieneGpsPreciso ? Colors.green : Colors.orange,
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.gps_fixed,
                      color: gps.tieneGpsPreciso ? Colors.green : Colors.orange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(gps.mensajeEstado,
                        style: TextStyle(
                          color: gps.tieneGpsPreciso
                              ? Colors.green.shade700
                              : Colors.orange.shade700,
                        )),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text('MEDIDOR NUEVO (si aplica)',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A3C78),
                    fontSize: 14)),
            const SizedBox(height: 12),

            TextFormField(
              controller: _numMedidorNuevoCtrl,
              decoration: const InputDecoration(
                labelText: 'Numero de Serie Nuevo',
                prefixIcon: Icon(Icons.electrical_services),
              ),
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _codMedidorNuevoCtrl,
              decoration: const InputDecoration(
                labelText: 'Codigo de Barra / Sticker',
                prefixIcon: Icon(Icons.qr_code),
              ),
            ),
            const SizedBox(height: 20),

            const Text('LECTURA ACTUAL',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A3C78),
                    fontSize: 14)),
            const SizedBox(height: 12),

            TextFormField(
              controller: _lecturaCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
              ],
              decoration: const InputDecoration(
                labelText: 'Lectura Actual (kWh)',
                prefixIcon: Icon(Icons.speed),
              ),
              validator: (v) {
                if (v != null && v.isNotEmpty && double.tryParse(v) == null) {
                  return 'Ingresa un numero valido';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            TextFormField(
              controller: _observacionesCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Observaciones',
                prefixIcon: Icon(Icons.notes),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: _guardando
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.save),
                label: const Text('GUARDAR EN TRICSON',
                    style: TextStyle(fontSize: 16)),
                onPressed: _guardando ? null : _guardar,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tarjetaInfo(String titulo, List<Widget> filas) => Card(
        elevation: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: const BoxDecoration(
                color: Color(0xFF1A3C78),
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Text(titulo,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(children: filas),
            ),
          ],
        ),
      );

  Widget _filaDato(String label, String valor) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: 130,
              child: Text(label,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A3C78),
                      fontSize: 13)),
            ),
            Expanded(
                child: Text(valor.isEmpty ? '-' : valor,
                    style: const TextStyle(fontSize: 13))),
          ],
        ),
      );
}
