import 'package:flutter/material.dart';

import '../screens/cognito_login_screen.dart';
import '../services/app_session.dart';

// accion protegida
// regresa true si puede seguir
Future<bool> requireAccount(BuildContext context) async {
  if (AppSession.canWrite) return true;

  // pedir cuenta mycilinder
  final goToLogin = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: const Color(0xFFF4EFE6),
      title: const Text('Necesitas una cuenta MyCilinder'),
      content: const Text(
        'Para subir videos, comentar o dar like entra con tu cuenta de '
        'MyCilinder. Si no tienes una, puedes crearla.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Ahora no'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Entrar'),
        ),
      ],
    ),
  );

  // ir al login
  if (goToLogin == true && context.mounted) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => const CognitoLoginScreen(),
    ));
  }
  return false;
}
