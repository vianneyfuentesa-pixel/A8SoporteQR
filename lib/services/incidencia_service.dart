import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/incidencia.dart';

/// Acceso a Firestore. Aquí viven las cuatro operaciones del CRUD.
class IncidenciaService {
  final _col = FirebaseFirestore.instance.collection('incidencias');

  // CREATE: sin conexión Firestore encola la escritura; por eso no se espera (await).
  Future<void> crear(Incidencia i) async {
    _col.add(i.toMap());
  }

  // READ
  Stream<List<Incidencia>> porEquipo(String equipoId) => _col
      .where('equipoId', isEqualTo: equipoId)
      .orderBy('fecha', descending: true)
      .snapshots(includeMetadataChanges: true)
      .map((s) => s.docs.map(Incidencia.fromDoc).toList());

  Stream<List<Incidencia>> delTecnico() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return _col
        .where('tecnicoId', isEqualTo: uid)
        .orderBy('fecha', descending: true)
        .snapshots(includeMetadataChanges: true)
        .map((s) => s.docs.map(Incidencia.fromDoc).toList());
  }

  Stream<List<Incidencia>> todas({String? estatus}) {
    Query<Map<String, dynamic>> q = _col;
    if (estatus != null) q = q.where('estatus', isEqualTo: estatus);
    return q
        .orderBy('fecha', descending: true)
        .limit(100)
        .snapshots(includeMetadataChanges: true)
        .map((s) => s.docs.map(Incidencia.fromDoc).toList());
  }

  // UPDATE
  Future<void> actualizar(String id, Incidencia i) async {
    _col.doc(id).update({
      'tipo': i.tipo,
      'descripcion': i.descripcion,
      'acciones': i.acciones,
      'estatus': i.estatus,
    });
  }

  // DELETE
  Future<void> borrar(String id) async {
    _col.doc(id).delete();
  }

  Future<String> rolActual() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final d = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    return (d.data()?['rol'] as String?) ?? 'tecnico';
  }

  Future<Map<String, dynamic>?> equipo(String qr) async {
    final d = await FirebaseFirestore.instance.collection('equipos').doc(qr).get();
    return d.data();
  }
}
