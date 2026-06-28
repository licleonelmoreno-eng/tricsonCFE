import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/orden.dart';
import '../models/usuario.dart';

class FirestoreService {
  static final _db = FirebaseFirestore.instance;

  static Future<List<Orden>> cargarOrdenesUsuario(String usuarioId) async {
    final snap = await _db
        .collection('ordenes')
        .where('usuarioId', isEqualTo: usuarioId)
        .where('estado', whereIn: ['pendiente', 'enProceso'])
        .orderBy('actualizadoEn', descending: true)
        .get();
    return snap.docs.map((d) => Orden.fromFirestore(d)).toList();
  }

  static Future<void> guardarOrden(Orden orden) async {
    await _db.collection('ordenes').doc(orden.id).set(
          orden.toFirestore(),
          SetOptions(merge: true),
        );
  }

  static Future<void> actualizarCampos(
      String ordenId, Map<String, dynamic> campos) async {
    campos['actualizadoEn'] = FieldValue.serverTimestamp();
    await _db.collection('ordenes').doc(ordenId).update(campos);
  }

  static Future<Usuario?> obtenerUsuario(String uid) async {
    final doc = await _db.collection('usuarios').doc(uid).get();
    if (!doc.exists) return null;
    return Usuario.fromFirestore(doc.data()!, doc.id);
  }

  static Stream<List<Orden>> streamOrdenes(String usuarioId) {
    return _db
        .collection('ordenes')
        .where('usuarioId', isEqualTo: usuarioId)
        .where('estado', whereIn: ['pendiente', 'enProceso'])
        .orderBy('actualizadoEn', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Orden.fromFirestore(d)).toList());
  }

  static Future<void> marcarSincronizadoAmobile(String ordenId) async {
    await _db.collection('ordenes').doc(ordenId).update({
      'sincronizadoAmobile': true,
      'fechaSincAmobile': DateTime.now().toIso8601String(),
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
  }
}
