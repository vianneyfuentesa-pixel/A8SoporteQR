import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _correo = TextEditingController();
  final _clave = TextEditingController();
  bool _cargando = false;
  String? _error;

  Future<void> _entrar() async {
    setState(() { _cargando = true; _error = null; });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _correo.text.trim(),
        password: _clave.text,
      );
    } on FirebaseAuthException {
      setState(() => _error = 'Correo o contraseña incorrectos, o sin conexión.');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  void dispose() { _correo.dispose(); _clave.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(children: [
              Container(
                width: 84, height: 84,
                decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(22)),
                alignment: Alignment.center,
                child: const Text('QR', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 12),
              Text('SoporteQR', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: c.primary, fontWeight: FontWeight.bold)),
              const Text('Bitácora móvil de soporte técnico'),
              const SizedBox(height: 28),
              TextField(controller: _correo, keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Correo institucional', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: _clave, obscureText: true,
                  decoration: const InputDecoration(labelText: 'Contraseña', border: OutlineInputBorder())),
              if (_error != null) Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(_error!, style: TextStyle(color: c.error)),
              ),
              const SizedBox(height: 18),
              FilledButton(onPressed: _cargando ? null : _entrar,
                  child: _cargando ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Iniciar sesión')),
              const SizedBox(height: 12),
              const Text('El primer acceso requiere conexión.\nDespués podrás trabajar sin señal.', textAlign: TextAlign.center),
            ]),
          ),
        ),
      ),
    );
  }
}
