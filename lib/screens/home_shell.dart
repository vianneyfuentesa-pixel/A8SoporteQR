import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/incidencia_service.dart';
import 'incidencias_screen.dart';
import 'pendientes_screen.dart';
import 'scan_screen.dart';

/// Barra de navegación inferior (pantallas 2, 5 y 6).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final _svc = IncidenciaService();
  int _i = 0;
  String _rol = 'tecnico';

  @override
  void initState() {
    super.initState();
    _svc.rolActual().then((r) { if (mounted) setState(() => _rol = r); });
  }

  @override
  Widget build(BuildContext context) {
    final esCoord = _rol == 'coordinador';
    final paginas = <Widget>[
      const ScanScreen(),
      const PendientesScreen(),
      if (esCoord) const IncidenciasScreen(),
    ];
    final destinos = <NavigationDestination>[
      const NavigationDestination(icon: Icon(Icons.qr_code_scanner), label: 'Escanear'),
      const NavigationDestination(icon: Icon(Icons.cloud_upload_outlined), label: 'Pendientes'),
      if (esCoord) const NavigationDestination(icon: Icon(Icons.list_alt), label: 'Incidencias'),
    ];
    if (_i >= paginas.length) _i = 0;
    return Scaffold(
      appBar: AppBar(
        title: const Text('SoporteQR'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: paginas[_i],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        destinations: destinos,
        onDestinationSelected: (v) => setState(() => _i = v),
      ),
    );
  }
}
