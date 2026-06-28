import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/usuario.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get firebaseUser => _auth.currentUser;
  Usuario? usuario;
  bool cargando = false;
  String? error;

  bool get autenticado => firebaseUser != null && usuario != null;

  Future<bool> login(String email, String password) async {
    cargando = true;
    error = null;
    notifyListeners();
    try {
      final cred = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      final doc =
          await _db.collection('usuarios').doc(cred.user!.uid).get();
      if (!doc.exists) {
        error = 'Usuario no registrado en el sistema.';
        await _auth.signOut();
        cargando = false;
        notifyListeners();
        return false;
      }
      usuario = Usuario.fromFirestore(
          doc.data() as Map<String, dynamic>, doc.id);
      if (!usuario!.activo) {
        error = 'Usuario inactivo. Contacta al supervisor.';
        await _auth.signOut();
        usuario = null;
        cargando = false;
        notifyListeners();
        return false;
      }
      cargando = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      error = _mensajeError(e.code);
      cargando = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    usuario = null;
    notifyListeners();
  }

  String _mensajeError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Usuario no encontrado.';
      case 'wrong-password':
        return 'Contrasena incorrecta.';
      case 'too-many-requests':
        return 'Demasiados intentos. Intenta mas tarde.';
      default:
        return 'Error de autenticacion. Verifica tus datos.';
    }
  }
}
