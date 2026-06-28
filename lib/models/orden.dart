import 'package:cloud_firestore/cloud_firestore.dart';

enum EstadoOrden { pendiente, enProceso, terminada, rechazada }
enum TipoTarea {
  cambioMedidor,
  cambioMedidorDanado,
  cambioMedidorContratista,
  contrato,
  contratoBT,
  medidorRobado,
  programaEspecifico,
  relocalizacion,
  revisionMedidor,
  tomaLecturasMT,
  trabajosRedSubter,
  verificarMedidorBT,
  verificarMedidorMT,
  verificarMedidorEmpleado,
  sinAfectacion,
  ctoTarifaHoraria,
  restablecimientoLibranza,
}

class Orden {
  final String id;
  final String folioOrden;
  final String numeroCuenta;
  final String nombreCliente;
  final String domicilio;
  final String colonia;
  final String municipio;
  final TipoTarea tipoTarea;
  EstadoOrden estado;
  final String rpu;
  final String numeroMedidor;
  final String tipoMedidor;
  final double lecturaAnterior;
  final String codigoMedidor;
  final String codigoLote;
  final String region;
  final String zona;
  final String ruta;
  final String cuadrilla;

  // GPS
  double? gpsLatitud;
  double? gpsLongitud;
  double? gpsPrecision;
  DateTime? gpsFechaHora;

  // Tiempos
  DateTime? fechaHoraInicio;
  DateTime? fechaHoraFin;
  String? fechaHoraServidor;

  // Captura
  String? observaciones;
  List<String> fotosUrls;
  String? firmaUrl;
  String? usuarioId;
  String? usuarioNombre;

  // Datos nuevos medidor (si aplica)
  String? numeroMedidorNuevo;
  String? codigoMedidorNuevo;
  double? lecturaActual;

  // Sync
  bool sincronizadoAmobile;
  DateTime? fechaSincAmobile;

  Orden({
    required this.id,
    required this.folioOrden,
    required this.numeroCuenta,
    required this.nombreCliente,
    required this.domicilio,
    required this.colonia,
    required this.municipio,
    required this.tipoTarea,
    this.estado = EstadoOrden.pendiente,
    required this.rpu,
    required this.numeroMedidor,
    required this.tipoMedidor,
    required this.lecturaAnterior,
    this.codigoMedidor = '',
    this.codigoLote = '',
    this.region = '',
    this.zona = '',
    this.ruta = '',
    this.cuadrilla = '',
    this.gpsLatitud,
    this.gpsLongitud,
    this.gpsPrecision,
    this.gpsFechaHora,
    this.fechaHoraInicio,
    this.fechaHoraFin,
    this.fechaHoraServidor,
    this.observaciones,
    this.fotosUrls = const [],
    this.firmaUrl,
    this.usuarioId,
    this.usuarioNombre,
    this.numeroMedidorNuevo,
    this.codigoMedidorNuevo,
    this.lecturaActual,
    this.sincronizadoAmobile = false,
    this.fechaSincAmobile,
  });

  Map<String, dynamic> toFirestore() => {
        'id': id,
        'folioOrden': folioOrden,
        'numeroCuenta': numeroCuenta,
        'nombreCliente': nombreCliente,
        'domicilio': domicilio,
        'colonia': colonia,
        'municipio': municipio,
        'tipoTarea': tipoTarea.name,
        'estado': estado.name,
        'rpu': rpu,
        'numeroMedidor': numeroMedidor,
        'tipoMedidor': tipoMedidor,
        'lecturaAnterior': lecturaAnterior,
        'codigoMedidor': codigoMedidor,
        'codigoLote': codigoLote,
        'region': region,
        'zona': zona,
        'ruta': ruta,
        'cuadrilla': cuadrilla,
        'gpsLatitud': gpsLatitud,
        'gpsLongitud': gpsLongitud,
        'gpsPrecision': gpsPrecision,
        'gpsFechaHora': gpsFechaHora?.toIso8601String(),
        'fechaHoraInicio': fechaHoraInicio?.toIso8601String(),
        'fechaHoraFin': fechaHoraFin?.toIso8601String(),
        'fechaHoraServidor': fechaHoraServidor,
        'observaciones': observaciones,
        'fotosUrls': fotosUrls,
        'firmaUrl': firmaUrl,
        'usuarioId': usuarioId,
        'usuarioNombre': usuarioNombre,
        'numeroMedidorNuevo': numeroMedidorNuevo,
        'codigoMedidorNuevo': codigoMedidorNuevo,
        'lecturaActual': lecturaActual,
        'sincronizadoAmobile': sincronizadoAmobile,
        'fechaSincAmobile': fechaSincAmobile?.toIso8601String(),
        'actualizadoEn': FieldValue.serverTimestamp(),
      };

  factory Orden.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Orden(
      id: doc.id,
      folioOrden: d['folioOrden'] ?? '',
      numeroCuenta: d['numeroCuenta'] ?? '',
      nombreCliente: d['nombreCliente'] ?? '',
      domicilio: d['domicilio'] ?? '',
      colonia: d['colonia'] ?? '',
      municipio: d['municipio'] ?? '',
      tipoTarea: TipoTarea.values.firstWhere(
        (e) => e.name == d['tipoTarea'],
        orElse: () => TipoTarea.revisionMedidor,
      ),
      estado: EstadoOrden.values.firstWhere(
        (e) => e.name == d['estado'],
        orElse: () => EstadoOrden.pendiente,
      ),
      rpu: d['rpu'] ?? '',
      numeroMedidor: d['numeroMedidor'] ?? '',
      tipoMedidor: d['tipoMedidor'] ?? '',
      lecturaAnterior: (d['lecturaAnterior'] as num?)?.toDouble() ?? 0,
      codigoMedidor: d['codigoMedidor'] ?? '',
      codigoLote: d['codigoLote'] ?? '',
      region: d['region'] ?? '',
      zona: d['zona'] ?? '',
      ruta: d['ruta'] ?? '',
      cuadrilla: d['cuadrilla'] ?? '',
      gpsLatitud: (d['gpsLatitud'] as num?)?.toDouble(),
      gpsLongitud: (d['gpsLongitud'] as num?)?.toDouble(),
      gpsPrecision: (d['gpsPrecision'] as num?)?.toDouble(),
      observaciones: d['observaciones'],
      fotosUrls: List<String>.from(d['fotosUrls'] ?? []),
      firmaUrl: d['firmaUrl'],
      usuarioId: d['usuarioId'],
      usuarioNombre: d['usuarioNombre'],
      numeroMedidorNuevo: d['numeroMedidorNuevo'],
      codigoMedidorNuevo: d['codigoMedidorNuevo'],
      lecturaActual: (d['lecturaActual'] as num?)?.toDouble(),
      sincronizadoAmobile: d['sincronizadoAmobile'] ?? false,
    );
  }

  String get tipoTareaTexto {
    const map = {
      TipoTarea.cambioMedidor: 'CAMBIO DE MEDIDOR',
      TipoTarea.cambioMedidorDanado: 'CAMBIO DE MEDIDOR DANADO',
      TipoTarea.cambioMedidorContratista: 'CAMBIO DE MEDIDOR POR CONTRATISTA',
      TipoTarea.contrato: 'CONTRATO',
      TipoTarea.contratoBT: 'CONTRATO BT 3,5,5A,6,7,9',
      TipoTarea.medidorRobado: 'MEDIDOR ROBADO',
      TipoTarea.programaEspecifico: 'PROGRAMA ESPECIFICO (ZONA)',
      TipoTarea.relocalizacion: 'RELOCALIZACION DE MEDIDOR',
      TipoTarea.revisionMedidor: 'REVISION DE MEDIDOR',
      TipoTarea.tomaLecturasMT: 'TOMA DE LECTURAS MT',
      TipoTarea.trabajosRedSubter: 'TRABAJOS RED SUBTER',
      TipoTarea.verificarMedidorBT: 'VERIFICAR MEDIDOR BT (LIRE)',
      TipoTarea.verificarMedidorMT: 'VERIFICAR MEDIDOR MT (LIRE)',
      TipoTarea.verificarMedidorEmpleado: 'VERIFICAR MEDIDOR EMPLEADO/U.P.',
      TipoTarea.sinAfectacion: 'SIN AFECTACION DEL SUMINISTRO',
      TipoTarea.ctoTarifaHoraria: 'CTO TARIFA HORARIA',
      TipoTarea.restablecimientoLibranza: 'RESTABLECIMIENTO DE LIBRANZA',
    };
    return map[tipoTarea] ?? tipoTarea.name;
  }
}
