import 'package:flutter/material.dart';
import '../providers/gps_provider.dart';

class GpsStatusBar extends StatelessWidget {
  final GpsProvider gps;

  const GpsStatusBar({super.key, required this.gps});

  @override
  Widget build(BuildContext context) {
    final color = gps.tieneGpsPreciso ? Colors.green : Colors.orange;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: color.withOpacity(0.1),
      child: Row(
        children: [
          Icon(Icons.gps_fixed, size: 14, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              gps.mensajeEstado,
              style: TextStyle(fontSize: 12, color: color.shade700),
            ),
          ),
          if (gps.tieneGpsPreciso) ...[
            Text(
              '${gps.latitud.toStringAsFixed(6)}, ${gps.longitud.toStringAsFixed(6)}',
              style: TextStyle(fontSize: 10, color: color.shade700),
            ),
          ],
        ],
      ),
    );
  }
}
