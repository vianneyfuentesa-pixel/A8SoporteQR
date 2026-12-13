import 'package:cloud_firestore/cloud_firestore.dart';

const tiposFalla = ['Hardware', 'Software', 'Red', 'Impresión', 'Otro'];
const estatusValidos = ['Abierta', 'En proceso', 'Resuelta'];

class Incidencia {
  final String? id;
  final String equipoId;
  final String tecnicoId;
  final String tecnicoNombre;
  final String tipo;
  final String descripcion;
  final String acciones;
  final String estatus;
  final DateTime fecha;
  final bool pendienteSync;

  const Incidencia({
    this.id,
    required this.equipoId,
    required this.tecnicoId,
    required this.tecnicoNombre,
    required this.tipo,
    required this.descripcion,
    required this.acciones,
    required this.estatus,
    required this.fecha,
    this.pendienteSync = false,
  });

  Map<String, dynamic> toMap() => {
        'equipoId': equipoId,
        'tecnicoId': tecnicoId,
        'tecnicoNombre': tecnicoNombre,
        'tipo': tipo,
        'descripcion': descripcion,
        'acciones': acciones,
        'estatus': estatus,
        'fecha': Timestamp.fromDate(fecha),
      };

  factory Incidencia.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    return Incidencia(
      id: d.id,
      equipoId: m['equipoId'] ?? '',
      tecnicoId: m['tecnicoId'] ?? '',
      tecnicoNombre: m['tecnicoNombre'] ?? '',
      tipo: m['tipo'] ?? 'Otro',
      descripcion: m['descripcion'] ?? '',
      acciones: m['acciones'] ?? '',
      estatus: m['estatus'] ?? 'Abierta',
      fecha: (m['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
      pendienteSync: d.metadata.hasPendingWrites,
    );
  }
}
