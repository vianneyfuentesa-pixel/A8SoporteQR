import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/incidencia.dart';
import '../services/incidencia_service.dart';
import 'incidencia_form_screen.dart';

/// Pantalla 3: ficha del equipo + historial (READ) con editar y borrar.
class EquipoScreen extends StatelessWidget {
  final String equipoId;
  const EquipoScreen({super.key, required this.equipoId});

  @override
  Widget build(BuildContext context) {
    final svc = IncidenciaService();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final fmt = DateFormat('dd/MM/yyyy HH:mm');
    return Scaffold(
      appBar: AppBar(title: const Text('Ficha del equipo')),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: svc.equipo(equipoId),
        builder: (context, snap) {
          final eq = snap.data;
          return Column(children: [
            Card(
              margin: const EdgeInsets.all(12),
              child: ListTile(
                title: Text(eq?['modelo'] ?? 'Equipo $equipoId (sin ficha)',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('ID: $equipoId\nÁrea: ${eq?['area'] ?? '-'}\nResponsable: ${eq?['responsable'] ?? '-'}'),
                isThreeLine: true,
              ),
            ),
            const Align(alignment: Alignment.centerLeft,
                child: Padding(padding: EdgeInsets.symmetric(horizontal: 14),
                    child: Text('Historial de atenciones', style: TextStyle(fontWeight: FontWeight.bold)))),
            Expanded(
              child: StreamBuilder<List<Incidencia>>(
                stream: svc.porEquipo(equipoId),
                builder: (context, s) {
                  if (s.hasError) return const Center(child: Text('No se pudo cargar el historial.'));
                  final lista = s.data ?? [];
                  if (lista.isEmpty) return const Center(child: Text('Sin atenciones registradas.'));
                  return ListView.builder(
                    itemCount: lista.length,
                    itemBuilder: (context, i) {
                      final x = lista[i];
                      final esMia = x.tecnicoId == uid;
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        child: ListTile(
                          title: Text('${x.tipo}: ${x.descripcion}', maxLines: 2, overflow: TextOverflow.ellipsis),
                          subtitle: Text('${fmt.format(x.fecha)} · ${x.tecnicoNombre}\n${x.estatus}${x.pendienteSync ? ' · pendiente de enviar' : ''}'),
                          isThreeLine: true,
                          trailing: esMia
                              ? Row(mainAxisSize: MainAxisSize.min, children: [
                                  IconButton(icon: const Icon(Icons.edit), tooltip: 'Editar', // UPDATE
                                      onPressed: () => Navigator.push(context, MaterialPageRoute(
                                          builder: (_) => IncidenciaFormScreen(equipoId: equipoId, existente: x)))),
                                  // Las reglas solo permiten borrar mientras esté 'Abierta'.
                                  if (x.estatus == 'Abierta')
                                    IconButton(icon: const Icon(Icons.delete_outline), tooltip: 'Borrar', // DELETE
                                        onPressed: () => _confirmarBorrado(context, svc, x)),
                                ])
                              : null,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: FilledButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => IncidenciaFormScreen(equipoId: equipoId))),
                child: const Text('+ Registrar incidencia'),
              ),
            ),
          ]);
        },
      ),
    );
  }

  Future<void> _confirmarBorrado(BuildContext context, IncidenciaService svc, Incidencia x) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('¿Borrar registro?'),
        content: const Text('Esta acción no se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Borrar')),
        ],
      ),
    );
    if (ok == true && x.id != null) await svc.borrar(x.id!);
  }
}
