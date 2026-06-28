import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/orden.dart';

class OrdenProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  List<Orden> ordenes = [];
  Orden? ordenActual;
  bool cargando = false;

  Future<void> cargarOrdenes(String usuarioId) async {
    cargando = true;
    notifyListeners();
    try {
      final snap = await _db
          .collection('ordenes')
          .where('usuarioId', isEqualTo: usuarioId)
          .where('estado', whereIn: ['pendiente', 'enProceso'])
          .orderBy('actualizadoEn', descending: true)
          .get();
      ordenes = snap.docs.map((d) => Orden.fromFirestore(d)).toList();
    } catch (_) {}
    cargando = false;
    notifyListeners();
  }

  void seleccionarOrden(Orden orden) {
    ordenActual = orden;
    notifyListeners();
  }

  Future<void> actualizarOrden(Orden orden) async {
    await _db.collection('ordenes').doc(orden.id).update(orden.toFirestore());
    final idx = ordenes.indexWhere((o) => o.id == orden.id);
    if (idx >= 0) ordenes[idx] = orden;
    if (ordenActual?.id == orden.id) ordenActual = orden;
    notifyListeners();
  }

  Future<void> cerrarOrden(Orden orden) async {
    orden.estado = EstadoOrden.terminada;
    orden.fechaHoraFin = DateTime.now();
    await actualizarOrden(orden);
  }
}
