import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/orden_provider.dart';
import '../../providers/gps_provider.dart';
import '../../models/orden.dart';
import '../../widgets/gps_status_bar.dart';

class DetalleOrdenScreen extends StatelessWidget {
  final String ordenId;

  const DetalleOrdenScreen({super.key, required this.ordenId});

  @override
  Widget build(BuildContext context) {
    final ordenProv = context.watch<OrdenProvider>();
    final gps = context.watch<GpsProvider>();
    final orden = ordenProv.ordenActual;

    if (orden == null || orden.id != ordenId) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('OT: ${orden.folioOrden}'),
        leading: BackButton(onPressed: () => context.go('/ordenes')),
        actions: [
          if (!orden.sincronizadoAmobile)
            IconButton(
              icon: const Icon(Icons.sync),
              tooltip: 'Copiar a AMobile',
              onPressed: () => _mostrarDialogoAmobile(context, orden),
            ),
        ],
      ),
      body: Column(
        children: [
          GpsStatusBar(gps: gps),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _seccion('INFORMACION DEL CLIENTE', [
                    _fila('Nombre', orden.nombreCliente),
                    _fila('Domicilio', orden.domicilio),
                    _fila('Colonia', orden.colonia),
                    _fila('Municipio', orden.municipio),
                    _fila('RPU', orden.rpu),
                    _fila('No. Cuenta', orden.numeroCuenta),
                  ]),
                  const SizedBox(height: 16),
                  _seccion('DATOS DEL MEDIDOR', [
                    _fila('No. Medidor', orden.numeroMedidor),
                    _fila('Tipo', orden.tipoMedidor),
                    _fila('Lectura Anterior', orden.lecturaAnterior.toString()),
                    _fila('Codigo', orden.codigoMedidor),
                    _fila('Lote', orden.codigoLote),
                  ]),
                  const SizedBox(height: 16),
                  _seccion('TIPO DE TAREA', [
                    _fila('Tarea', orden.tipoTareaTexto),
                    _fila('Region', orden.region),
                    _fila('Zona', orden.zona),
                    _fila('Ruta', orden.ruta),
                    _fila('Cuadrilla', orden.cuadrilla),
                  ]),
                  if (orden.gpsLatitud != null) ...[
                    const SizedBox(height: 16),
                    _seccion('GPS CAPTURADO', [
                      _fila('Latitud', orden.gpsLatitud!.toStringAsFixed(6)),
                      _fila('Longitud', orden.gpsLongitud!.toStringAsFixed(6)),
                      _fila('Precision', '${orden.gpsPrecision?.toStringAsFixed(1)}m'),
                    ]),
                  ],
                  const SizedBox(height: 24),
                  _acciones(context, orden),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _seccion(String titulo, List<Widget> filas) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFF1A3C78),
              borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
            ),
            child: Text(
              titulo,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF1A3C78).withOpacity(0.3)),
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(8)),
            ),
            child: Column(children: filas),
          ),
        ],
      );

  Widget _fila(String label, String valor) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 140,
              child: Text(label,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13,
                      color: Color(0xFF1A3C78))),
            ),
            Expanded(
              child: Text(valor.isEmpty ? '-' : valor,
                  style: const TextStyle(fontSize: 13)),
            ),
          ],
        ),
      );

  Widget _acciones(BuildContext context, Orden orden) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElevatedButton.icon(
            icon: const Icon(Icons.electrical_services),
            label: const Text('CAPTURAR DATOS DEL MEDIDOR'),
            onPressed: () => context.go('/ordenes/${orden.id}/medidor'),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            icon: const Icon(Icons.photo_camera),
            label: const Text('EVIDENCIAS FOTOGRAFICAS'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
            ),
            onPressed: () => context.go('/ordenes/${orden.id}/evidencias'),
          ),
          const SizedBox(height: 12),
          if (orden.estado == EstadoOrden.enProceso)
            ElevatedButton.icon(
              icon: const Icon(Icons.check_circle),
              label: const Text('CERRAR ORDEN'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade700,
              ),
              onPressed: () => _cerrarOrden(context, orden),
            ),
        ],
      );

  void _mostrarDialogoAmobile(BuildContext context, Orden orden) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Copiar a AMobile'),
        content: const Text(
          'TRICSON abrira el Accessibility Service para rellenar los campos de AMobile con los datos de esta orden.\n\n'
          'NO se modificaran ni borraran los datos de TRICSON.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Iniciar Accessibility Service hacia AMobile
            },
            child: const Text('INICIAR'),
          ),
        ],
      ),
    );
  }

  void _cerrarOrden(BuildContext context, Orden orden) {
    final gps = context.read<GpsProvider>();
    if (!gps.tieneGpsPreciso) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Se requiere GPS preciso para cerrar la orden.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cerrar Orden'),
        content: const Text('Confirmas que el trabajo fue completado?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('NO'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final prov = context.read<OrdenProvider>();
              orden.gpsLatitud = gps.latitud;
              orden.gpsLongitud = gps.longitud;
              orden.gpsPrecision = gps.precision;
              orden.gpsFechaHora = DateTime.now();
              await prov.cerrarOrden(orden);
              if (context.mounted) context.go('/ordenes');
            },
            child: const Text('SI, CERRAR'),
          ),
        ],
      ),
    );
  }
}
