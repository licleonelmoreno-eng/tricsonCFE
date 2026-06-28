import 'package:flutter/services.dart';
import '../models/orden.dart';

class AccesibilidadService {
  static const _channel = MethodChannel('mx.com.tricson/accessibility');

  static Future<bool> estaHabilitado() async {
    try {
      return await _channel.invokeMethod<bool>('isAccessibilityEnabled') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> abrirConfiguracion() async {
    try {
      await _channel.invokeMethod('openAccessibilitySettings');
    } catch (_) {}
  }

  /// Envía los datos de la orden al AccessibilityService para rellenar AMobile.
  /// AMobile debe estar abierta en pantalla.
  static Future<bool> rellenarAmobile(Orden orden) async {
    final datos = <String, String>{
      'folioOrden': orden.folioOrden,
      'numeroCuenta': orden.numeroCuenta,
      'rpu': orden.rpu,
      'numeroMedidor': orden.numeroMedidor,
      'lecturaAnterior': orden.lecturaAnterior.toStringAsFixed(1),
      'nombreCliente': orden.nombreCliente,
      'domicilio': orden.domicilio,
      'colonia': orden.colonia,
      'municipio': orden.municipio,
      'tipoTarea': orden.tipoTareaTexto,
      if (orden.gpsLatitud != null)
        'latitud': orden.gpsLatitud!.toStringAsFixed(6),
      if (orden.gpsLongitud != null)
        'longitud': orden.gpsLongitud!.toStringAsFixed(6),
      if (orden.numeroMedidorNuevo != null)
        'numeroMedidorNuevo': orden.numeroMedidorNuevo!,
      if (orden.lecturaActual != null)
        'lecturaActual': orden.lecturaActual!.toStringAsFixed(1),
      if (orden.observaciones != null)
        'observaciones': orden.observaciones!,
    };
    try {
      final ok = await _channel.invokeMethod<bool>('fillAmobileFields', datos);
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }
}
