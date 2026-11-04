import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:flutter/material.dart';
import 'auth_gate.dart';

// cuenta
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  // ir login
  void _goToLogin(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthGate()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ProfileScreen(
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

      // icono perfil
      avatar: const CircleAvatar(
        radius: 60,
        backgroundColor: Color(0xFFD9D2C5),
        child: Icon(
          Icons.person,
          size: 70,
          color: Color(0xFF1E1E1E),
        ),
      ),

      // confirmar eliminar
      showDeleteConfirmationDialog: true,

      // acciones
      actions: [
        // cerrar sesion
        SignedOutAction((context) {
          _goToLogin(context);
        }),

        // eliminar cuenta
        AccountDeletedAction((context, user) {
          _goToLogin(context);
        }),
      ],
    );
  }
}
