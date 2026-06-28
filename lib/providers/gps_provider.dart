import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

enum GpsEstado { desactivado, sinPermiso, buscando, precisionBaja, listo }

class GpsProvider extends ChangeNotifier {
  GpsEstado estado = GpsEstado.buscando;
  Position? posicionActual;
  StreamSubscription<Position>? _sub;

  static const double precisionMinima = 15.0; // metros

  double get latitud => posicionActual?.latitude ?? 0;
  double get longitud => posicionActual?.longitude ?? 0;
  double get precision => posicionActual?.accuracy ?? 999;
  bool get tieneGpsPreciso => estado == GpsEstado.listo;

  Future<bool> iniciar() async {
    bool servicioActivo = await Geolocator.isLocationServiceEnabled();
    if (!servicioActivo) {
      estado = GpsEstado.desactivado;
      notifyListeners();
      return false;
    }

    LocationPermission permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }
    if (permiso == LocationPermission.deniedForever ||
        permiso == LocationPermission.denied) {
      estado = GpsEstado.sinPermiso;
      notifyListeners();
      return false;
    }

    estado = GpsEstado.buscando;
    notifyListeners();

    const settings = LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 5,
    );

    _sub = Geolocator.getPositionStream(locationSettings: settings).listen(
      (pos) {
        posicionActual = pos;
        estado = pos.accuracy <= precisionMinima
            ? GpsEstado.listo
            : GpsEstado.precisionBaja;
        notifyListeners();
      },
      onError: (_) {
        estado = GpsEstado.desactivado;
        notifyListeners();
      },
    );
    return true;
  }

  void detener() {
    _sub?.cancel();
    _sub = null;
  }

  String get mensajeEstado {
    switch (estado) {
      case GpsEstado.desactivado:
        return 'GPS desactivado. Activa la ubicacion.';
      case GpsEstado.sinPermiso:
        return 'Sin permiso de ubicacion.';
      case GpsEstado.buscando:
        return 'Buscando senal GPS...';
      case GpsEstado.precisionBaja:
        return 'Precision GPS baja (${precision.toStringAsFixed(0)}m). Espera...';
      case GpsEstado.listo:
        return 'GPS listo (${precision.toStringAsFixed(0)}m)';
    }
  }

  @override
  void dispose() {
    detener();
    super.dispose();
  }
}
