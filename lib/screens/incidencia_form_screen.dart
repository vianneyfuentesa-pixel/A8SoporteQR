import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/incidencia.dart';
import '../services/incidencia_service.dart';

/// Pantalla 4: alta (CREATE) y edición (UPDATE) de una incidencia.
class IncidenciaFormScreen extends StatefulWidget {
  final String equipoId;
  final Incidencia? existente;
  const IncidenciaFormScreen({super.key, required this.equipoId, this.existente});
  @override
  State<IncidenciaFormScreen> createState() => _IncidenciaFormScreenState();
}

class _IncidenciaFormScreenState extends State<IncidenciaFormScreen> {
  final _form = GlobalKey<FormState>();
  final _svc = IncidenciaService();
  late String _tipo = widget.existente?.tipo ?? tiposFalla.first;
  late String _estatus = widget.existente?.estatus ?? estatusValidos.first;
  late final _desc = TextEditingController(text: widget.existente?.descripcion);
  late final _acc = TextEditingController(text: widget.existente?.acciones);

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    final u = FirebaseAuth.instance.currentUser!;
    final i = Incidencia(
      equipoId: widget.equipoId,
      tecnicoId: u.uid,
      tecnicoNombre: u.displayName ?? u.email ?? 'técnico',
      tipo: _tipo,
      descripcion: _desc.text.trim(),
      acciones: _acc.text.trim(),
      estatus: _estatus,
      fecha: widget.existente?.fecha ?? DateTime.now(),
    );
    if (widget.existente == null) {
      await _svc.crear(i);
    } else {
      await _svc.actualizar(widget.existente!.id!, i);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Registro guardado. Se sincronizará cuando haya conexión.')),
    );
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  void dispose() { _desc.dispose(); _acc.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final editando = widget.existente != null;
    return Scaffold(
      appBar: AppBar(title: Text(editando ? 'Editar incidencia' : 'Nueva incidencia')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          TextFormField(initialValue: widget.equipoId, enabled: false,
              decoration: const InputDecoration(labelText: 'Equipo', border: OutlineInputBorder())),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            value: _tipo,
            decoration: const InputDecoration(labelText: 'Tipo de falla', border: OutlineInputBorder()),
            items: tiposFalla.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
            onChanged: (v) => setState(() => _tipo = v!),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _desc, maxLines: 3, maxLength: 500,
            decoration: const InputDecoration(labelText: 'Descripción', border: OutlineInputBorder()),
            validator: (v) => (v == null || v.trim().length < 5) ? 'Describe la falla (mínimo 5 caracteres).' : null,
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _acc, maxLines: 3, maxLength: 500,
            decoration: const InputDecoration(labelText: 'Acciones realizadas', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: estatusValidos.map((e) => ButtonSegment(value: e, label: Text(e))).toList(),
            selected: {_estatus},
            onSelectionChanged: (s) => setState(() => _estatus = s.first),
          ),
          const SizedBox(height: 22),
          FilledButton(onPressed: _guardar, child: const Text('Guardar registro')),
        ]),
      ),
    );
  }
}
