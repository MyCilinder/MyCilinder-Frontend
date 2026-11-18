import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:firebase_ui_oauth_google/firebase_ui_oauth_google.dart';
import 'package:flutter/material.dart';
import '../services/cognito_auth.dart';
import '../widgets/app_logo.dart';
import 'cognito_login_screen.dart';
import 'feed_screen.dart';

// id google
const String googleClientId = '732166287666-609d8ah20basc3rpc23uk934utu0guee.apps.googleusercontent.com';

// login o feed
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    // ver sesion cognito
    return ListenableBuilder(
      listenable: CognitoAuth.instance,
      builder: (context, _) {
        final cognito = CognitoAuth.instance;

        // con cognito feed
        if (cognito.isLoggedIn) {
          return FeedScreen(userName: cognito.displayName);
        }

        return _firebaseGate();
      },
    );
  }

  // ver sesion firebase
  Widget _firebaseGate() {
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
                child: AppLogo(),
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
              return Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // boton cognito
                    OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => const CognitoLoginScreen(),
                        ));
                      },
                      child: const Text('Entrar con cuenta MyCilinder'),
                    ),
                    const SizedBox(height: 16),

                    const Text(
                      'Al iniciar sesión aceptas nuestros términos y condiciones.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF7A746B)),
                    ),
                  ],
                ),
              );
            },

            // logo lado
            sideBuilder: (context, shrinkOffset) {
              return const Center(child: AppLogo());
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
