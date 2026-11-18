import 'package:flutter/material.dart';

import '../services/api_exception.dart';
import '../services/cognito_auth.dart';
import '../widgets/auth_layout.dart';
import 'cognito_login_screen.dart';

// codigo de verificacion
class CognitoConfirmScreen extends StatefulWidget {
  const CognitoConfirmScreen({super.key, required this.email});

  final String email;

  @override
  State<CognitoConfirmScreen> createState() => _CognitoConfirmScreenState();
}

class _CognitoConfirmScreenState extends State<CognitoConfirmScreen> {
  // campo
  final _codeController = TextEditingController();

  bool _loading = false;
  bool _resending = false;
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  // confirmar
  Future<void> _confirm() async {
    final code = _codeController.text.trim();

    // seis numeros
    if (!RegExp(r'^[0-9]{6}$').hasMatch(code)) {
      setState(() => _error = 'El código tiene 6 números.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await CognitoAuth.instance.confirm(email: widget.email, code: code);

      // ir a login
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cuenta confirmada, ya puedes entrar.')),
      );
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => CognitoLoginScreen(email: widget.email),
      ));
    } on ApiException catch (e) {
      setState(() {
        _loading = false;
        if (e.hasRule('invalid-code')) {
          _error = 'El código no es correcto.';
        } else if (e.hasRule('expired-code')) {
          _error = 'El código expiró, pide uno nuevo.';
        } else {
          _error = e.message;
        }
      });
    }
  }

  // reenviar
  Future<void> _resend() async {
    setState(() {
      _resending = true;
      _error = null;
    });

    try {
      await CognitoAuth.instance.resendCode(widget.email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Te mandamos un código nuevo.')),
      );
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Confirma tu cuenta',
      subtitle: 'Escribe el código que llegó a ${widget.email}',
      children: [
        // codigo
        TextField(
          controller: _codeController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          autofillHints: const [AutofillHints.oneTimeCode],
          onSubmitted: (_) => _confirm(),
          decoration: const InputDecoration(
            labelText: 'Código',
            counterText: '',
          ),
        ),
        const SizedBox(height: 28),

        // boton confirmar
        AuthButton(label: 'Confirmar', loading: _loading, onPressed: _confirm),
        AuthError(_error),
        const SizedBox(height: 16),

        // reenviar codigo
        TextButton(
          onPressed: _resending ? null : _resend,
          child: const Text('Mandar otro código'),
        ),
      ],
    );
  }
}
