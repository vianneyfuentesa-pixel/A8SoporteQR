import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'equipo_screen.dart';

/// Pantalla 2: lee el QR del equipo o permite capturar el ID a mano.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _ctrl = MobileScannerController(formats: [BarcodeFormat.qrCode]);
  bool _abriendo = false;

  // Solo se aceptan identificadores con el formato esperado (validación de entrada).
  static final _formato = RegExp(r'^EQ-\d{5}$');

  Future<void> _abrir(String? valor) async {
    if (_abriendo) return;
    if (valor == null || !_formato.hasMatch(valor)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Código no reconocido. Intenta de nuevo o ingrésalo a mano.')),
      );
      return;
    }
    _abriendo = true;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => EquipoScreen(equipoId: valor)));
    _abriendo = false;
  }

  Future<void> _manual() async {
    final t = TextEditingController();
    final v = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('ID del equipo'),
        content: TextField(controller: t, textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(hintText: 'EQ-00482')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, t.text.trim().toUpperCase()), child: const Text('Abrir')),
        ],
      ),
    );
    if (v != null) _abrir(v);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            // En el navegador no se usa la cámara: se captura el ID a mano.
            child: kIsWeb
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('El escáner de cámara está disponible en la app móvil.\nEn el navegador usa «Ingresar código manualmente».',
                          textAlign: TextAlign.center),
                    ),
                  )
                : MobileScanner(
                    controller: _ctrl,
                    onDetect: (cap) => _abrir(cap.barcodes.isEmpty ? null : cap.barcodes.first.rawValue),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        const Text('Apunta al código QR del equipo'),
        const SizedBox(height: 8),
        OutlinedButton(
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: _manual,
          child: const Text('Ingresar código manualmente'),
        ),
      ]),
    );
  }
}
