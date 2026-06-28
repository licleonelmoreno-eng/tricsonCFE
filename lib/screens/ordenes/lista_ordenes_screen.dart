import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/orden_provider.dart';
import '../../providers/gps_provider.dart';
import '../../models/orden.dart';
import '../../widgets/gps_status_bar.dart';

class ListaOrdenesScreen extends StatefulWidget {
  const ListaOrdenesScreen({super.key});

  @override
  State<ListaOrdenesScreen> createState() => _ListaOrdenesScreenState();
}

class _ListaOrdenesScreenState extends State<ListaOrdenesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.usuario != null) {
        context.read<OrdenProvider>().cargarOrdenes(auth.usuario!.id);
      }
    });
  }

  Color _colorEstado(EstadoOrden estado) {
    switch (estado) {
      case EstadoOrden.pendiente:
        return Colors.orange;
      case EstadoOrden.enProceso:
        return Colors.blue;
      case EstadoOrden.terminada:
        return Colors.green;
      case EstadoOrden.rechazada:
        return Colors.red;
    }
  }

  String _textoEstado(EstadoOrden estado) {
    switch (estado) {
      case EstadoOrden.pendiente:
        return 'PENDIENTE';
      case EstadoOrden.enProceso:
        return 'EN PROCESO';
      case EstadoOrden.terminada:
        return 'TERMINADA';
      case EstadoOrden.rechazada:
        return 'RECHAZADA';
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final ordenes = context.watch<OrdenProvider>();
    final gps = context.watch<GpsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('TRICSON CFE'),
            if (auth.usuario != null)
              Text(
                auth.usuario!.nombre,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
            onPressed: () {
              if (auth.usuario != null) {
                ordenes.cargarOrdenes(auth.usuario!.id);
              }
            },
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'logout') {
                await auth.logout();
                if (mounted) context.go('/login');
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'logout', child: Text('Cerrar sesion')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          GpsStatusBar(gps: gps),
          Expanded(
            child: ordenes.cargando
                ? const Center(child: CircularProgressIndicator())
                : ordenes.ordenes.isEmpty
                    ? _sinOrdenes()
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: ordenes.ordenes.length,
                        itemBuilder: (ctx, i) =>
                            _tarjetaOrden(ctx, ordenes.ordenes[i]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _sinOrdenes() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_outlined, size: 72, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text('Sin ordenes asignadas',
                style: TextStyle(fontSize: 18, color: Colors.grey)),
            const SizedBox(height: 8),
            const Text('Toca el boton de actualizar para verificar',
                style: TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ),
      );

  Widget _tarjetaOrden(BuildContext ctx, Orden orden) {
    final colorEstado = _colorEstado(orden.estado);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colorEstado.withOpacity(0.4), width: 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          context.read<OrdenProvider>().seleccionarOrden(orden);
          ctx.go('/ordenes/${orden.id}');
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Folio: ${orden.folioOrden}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF1A3C78),
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: colorEstado.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: colorEstado),
                    ),
                    child: Text(
                      _textoEstado(orden.estado),
                      style: TextStyle(
                          color: colorEstado,
                          fontSize: 11,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                orden.nombreCliente,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
              ),
              Text(
                '${orden.domicilio}, ${orden.colonia}',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _chip(Icons.electrical_services, orden.tipoTareaTexto,
                      const Color(0xFF1A3C78)),
                  const SizedBox(width: 8),
                  if (orden.sincronizadoAmobile)
                    _chip(Icons.sync, 'Amobile', Colors.green),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.speed, size: 14, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Text('RPU: ${orden.rpu}',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                  const SizedBox(width: 12),
                  Icon(Icons.people, size: 14, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Text('Cta: ${orden.numeroCuenta}',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 11, color: color, fontWeight: FontWeight.w500)),
          ],
        ),
      );
}
