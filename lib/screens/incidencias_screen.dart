import 'package:flutter/material.dart';

import '../models/incidencia.dart';
import '../services/incidencia_service.dart';

/// Pantalla 6 (coordinador): consulta general con filtro por estatus.
class IncidenciasScreen extends StatefulWidget {
  const IncidenciasScreen({super.key});
  @override
  State<IncidenciasScreen> createState() => _IncidenciasScreenState();
}

class _IncidenciasScreenState extends State<IncidenciasScreen> {
  String? _filtro;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(10),
        child: Wrap(spacing: 8, children: [
          ChoiceChip(label: const Text('Todas'), selected: _filtro == null, onSelected: (_) => setState(() => _filtro = null)),
          for (final e in estatusValidos)
            ChoiceChip(label: Text(e), selected: _filtro == e, onSelected: (_) => setState(() => _filtro = e)),
        ]),
      ),
      Expanded(
        child: StreamBuilder<List<Incidencia>>(
          stream: IncidenciaService().todas(estatus: _filtro),
          builder: (context, s) {
            if (s.hasError) return const Center(child: Text('Sin permiso o sin conexión.'));
            final l = s.data ?? [];
            if (l.isEmpty) return const Center(child: Text('Sin incidencias.'));
            return ListView.builder(
              itemCount: l.length,
              itemBuilder: (_, i) => Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: ListTile(
                  title: Text('${l[i].equipoId} · ${l[i].tipo}'),
                  subtitle: Text('${l[i].tecnicoNombre} · ${l[i].descripcion}', maxLines: 2, overflow: TextOverflow.ellipsis),
                  trailing: Chip(label: Text(l[i].estatus)),
                ),
              ),
            );
          },
        ),
      ),
    ]);
  }
}
