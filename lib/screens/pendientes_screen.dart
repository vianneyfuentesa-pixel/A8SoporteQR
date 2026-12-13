import 'package:flutter/material.dart';

import '../models/incidencia.dart';
import '../services/incidencia_service.dart';

/// Pantalla 5: registros del técnico que aún no confirma el servidor.
class PendientesScreen extends StatelessWidget {
  const PendientesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Incidencia>>(
      stream: IncidenciaService().delTecnico(),
      builder: (context, s) {
        if (s.hasError) return const Center(child: Text('No se pudo leer la información local.'));
        final pend = (s.data ?? []).where((x) => x.pendienteSync).toList();
        return Column(children: [
          Container(
            width: double.infinity, margin: const EdgeInsets.all(12), padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFFFF0C9), borderRadius: BorderRadius.circular(12)),
            child: Text(pend.isEmpty
                ? 'Todo sincronizado.'
                : 'Hay ${pend.length} registro(s) por enviar. Se enviarán automáticamente al recuperar la señal.'),
          ),
          Expanded(
            child: ListView(children: [
              for (final x in pend)
                Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: ListTile(
                    leading: const Icon(Icons.cloud_off),
                    title: Text('${x.equipoId} · ${x.tipo}'),
                    subtitle: Text(x.descripcion, maxLines: 2, overflow: TextOverflow.ellipsis),
                    trailing: const Chip(label: Text('Pendiente')),
                  ),
                ),
            ]),
          ),
        ]);
      },
    );
  }
}
