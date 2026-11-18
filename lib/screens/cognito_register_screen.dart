import 'package:flutter/material.dart';

import '../services/api_exception.dart';
import '../services/cognito_auth.dart';
import '../widgets/auth_layout.dart';
import 'cognito_confirm_screen.dart';

// registro con cognito
class CognitoRegisterScreen extends StatefulWidget {
  const CognitoRegisterScreen({super.key});

  @override
  State<CognitoRegisterScreen> createState() => _CognitoRegisterScreenState();
}

class _CognitoRegisterScreenState extends State<CognitoRegisterScreen> {
  // campos
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _repeatController = TextEditingController();

  bool _hidePassword = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    _passwordController.dispose();
    _repeatController.dispose();
    super.dispose();
  }

  // revisar campos
  String? _validate(String email, String name, String password, String repeat) {
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Escribe un correo válido.';
    }
    if (name.isEmpty || name.length > 50) {
      return 'El nombre debe tener entre 1 y 50 caracteres.';
    }
    if (password.length < 8 ||
        !RegExp(r'[a-z]').hasMatch(password) ||
        !RegExp(r'[A-Z]').hasMatch(password) ||
        !RegExp(r'[0-9]').hasMatch(password) ||
        !RegExp(r'[^a-zA-Z0-9]').hasMatch(password)) {
      return 'La contraseña necesita 8 caracteres, una minúscula, '
          'una mayúscula, un número y un símbolo.';
    }
    if (password != repeat) {
      return 'Las contraseñas no coinciden.';
    }
    return null;
  }

  // crear cuenta
  Future<void> _register() async {
    final email = _emailController.text.trim();
    final name = _nameController.text.trim();
    final password = _passwordController.text;

    // validar
    final problem = _validate(email, name, password, _repeatController.text);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await CognitoAuth.instance.register(
        email: email,
        password: password,
        displayName: name,
      );

      // ir a codigo
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => CognitoConfirmScreen(email: email),
      ));
    } on ApiException catch (e) {
      setState(() {
        _loading = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Crear cuenta',
      subtitle: 'Te mandaremos un código a tu correo',
      children: [
        // correo
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          decoration: const InputDecoration(labelText: 'Correo electrónico'),
        ),
        const SizedBox(height: 14),

        // nombre
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          maxLength: 50,
          decoration: const InputDecoration(
            labelText: 'Nombre',
            counterText: '',
          ),
        ),
        const SizedBox(height: 14),

        // contrasena
        TextField(
          controller: _passwordController,
          obscureText: _hidePassword,
          autofillHints: const [AutofillHints.newPassword],
          decoration: InputDecoration(
            labelText: 'Contraseña',
            helperText: '8+ caracteres, mayúscula, minúscula, número y símbolo',
            suffixIcon: IconButton(
              icon: Icon(
                _hidePassword ? Icons.visibility : Icons.visibility_off,
              ),
              onPressed: () => setState(() => _hidePassword = !_hidePassword),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // repetir contrasena
        TextField(
          controller: _repeatController,
          obscureText: _hidePassword,
          onSubmitted: (_) => _register(),
          decoration: const InputDecoration(labelText: 'Confirmar contraseña'),
        ),
        const SizedBox(height: 28),

        // boton crear
        AuthButton(label: 'Crear cuenta', loading: _loading, onPressed: _register),
        AuthError(_error),
      ],
    );
  }
}
