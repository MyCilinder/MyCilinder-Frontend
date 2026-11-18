import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/api_exception.dart';
import '../services/cognito_auth.dart';
import '../services/profile_service.dart';
import '../widgets/auth_layout.dart';
import 'cognito_confirm_screen.dart';
import 'cognito_register_screen.dart';

// login con cognito
class CognitoLoginScreen extends StatefulWidget {
  const CognitoLoginScreen({super.key, this.email = ''});

  final String email;

  @override
  State<CognitoLoginScreen> createState() => _CognitoLoginScreenState();
}

class _CognitoLoginScreenState extends State<CognitoLoginScreen> {
  // campos
  late final _emailController = TextEditingController(text: widget.email);
  final _passwordController = TextEditingController();

  bool _hidePassword = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // entrar
  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    // campos vacios
    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = 'Escribe tu correo y tu contraseña.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await CognitoAuth.instance.login(email: email, password: password);

      // una sola sesion
      if (FirebaseAuth.instance.currentUser != null) {
        await FirebaseAuth.instance.signOut();
      }

      // nombre del perfil
      ProfileService().get().ignore();

      // volver al inicio
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on ApiException catch (e) {
      // cuenta sin confirmar
      if (e.hasRule('account-not-confirmed') && mounted) {
        setState(() => _loading = false);
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => CognitoConfirmScreen(email: email),
        ));
        return;
      }

      // credenciales malas
      setState(() {
        _loading = false;
        _error = e.status == 401
            ? 'Correo o contraseña incorrectos.'
            : e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Iniciar sesión',
      subtitle: 'Entra con tu cuenta de MyCilinder',
      children: [
        // correo
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          decoration: const InputDecoration(labelText: 'Correo electrónico'),
        ),
        const SizedBox(height: 14),

        // contrasena
        TextField(
          controller: _passwordController,
          obscureText: _hidePassword,
          autofillHints: const [AutofillHints.password],
          onSubmitted: (_) => _login(),
          decoration: InputDecoration(
            labelText: 'Contraseña',
            suffixIcon: IconButton(
              icon: Icon(
                _hidePassword ? Icons.visibility : Icons.visibility_off,
              ),
              onPressed: () => setState(() => _hidePassword = !_hidePassword),
            ),
          ),
        ),
        const SizedBox(height: 28),

        // boton entrar
        AuthButton(label: 'Iniciar sesión', loading: _loading, onPressed: _login),
        AuthError(_error),
        const SizedBox(height: 16),

        // ir a registro
        TextButton(
          onPressed: () {
            Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => const CognitoRegisterScreen(),
            ));
          },
          child: const Text('¿No tienes cuenta? Regístrate'),
        ),
      ],
    );
  }
}
