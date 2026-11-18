import 'package:flutter/material.dart';

import '../services/cognito_auth.dart';

// cuenta cognito
class CognitoAccountScreen extends StatelessWidget {
  const CognitoAccountScreen({super.key});

  // cerrar sesion
  Future<void> _logout(BuildContext context) async {
    await CognitoAuth.instance.logout();
    if (!context.mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final auth = CognitoAuth.instance;

    return Scaffold(
      // barra arriba
      appBar: AppBar(
        title: const Text(
          'Mi cuenta',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E1E1E),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // icono perfil
              const Align(
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: Color(0xFFD9D2C5),
                  child: Icon(
                    Icons.person,
                    size: 70,
                    color: Color(0xFF1E1E1E),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // nombre
              Text(
                auth.displayName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  color: Color(0xFF1E1E1E),
                ),
              ),

              // correo
              Text(
                auth.email,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF7A746B)),
              ),
              const SizedBox(height: 32),

              // boton cerrar sesion
              OutlinedButton.icon(
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout),
                label: const Text('Cerrar sesión'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
