import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:firebase_ui_oauth_google/firebase_ui_oauth_google.dart';
import 'package:flutter/material.dart';
import 'feed_screen.dart';

// id google
const String googleClientId = '732166287666-609d8ah20basc3rpc23uk934utu0guee.apps.googleusercontent.com';

// login o feed
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    // ver sesion
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // sin sesion login
        if (!snapshot.hasData) {
          return SignInScreen(
            // correo y google
            providers: [
              EmailAuthProvider(),
              GoogleProvider(clientId: googleClientId),
            ],

            // boton relleno
            styles: const {
              EmailFormStyle(signInButtonVariant: ButtonVariant.filled),
            },

            // ver contrasena
            showPasswordVisibilityToggle: true,

            // alto logo
            headerMaxExtent: 120,

            // logo
            headerBuilder: (context, constraints, shrinkOffset) {
              return const Padding(
                padding: EdgeInsets.fromLTRB(28, 40, 28, 0),
                child: _Logo(),
              );
            },

            // subtitulo
            subtitleBuilder: (context, action) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  action == AuthAction.signIn
                      ? 'Inicia sesión para continuar'
                      : 'Crea tu cuenta para empezar',
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF7A746B),
                  ),
                ),
              );
            },

            // terminos
            footerBuilder: (context, action) {
              return const Padding(
                padding: EdgeInsets.only(top: 16),
                child: Text(
                  'Al iniciar sesión aceptas nuestros términos y condiciones.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF7A746B)),
                ),
              );
            },

            // logo lado
            sideBuilder: (context, shrinkOffset) {
              return const Center(child: _Logo());
            },
          );
        }

        // con sesion feed
        final user = snapshot.data!;
        final name = (user.displayName != null && user.displayName!.isNotEmpty)
            ? user.displayName!
            : (user.email ?? '').split('@').first;
        return FeedScreen(userName: name);
      },
    );
  }
}

// logo
class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 30,
          decoration: BoxDecoration(
            color: const Color(0xFF6B6B6B),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.play_arrow_rounded,
              color: Colors.white, size: 24),
        ),
        const SizedBox(width: 8),
        const Text(
          'MyCilinder',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E1E1E),
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}
