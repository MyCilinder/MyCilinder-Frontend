import 'package:firebase_auth/firebase_auth.dart';

import 'cognito_auth.dart';

// tipo de sesion
enum SessionType { none, firebase, cognito }

// sesion de la app
class AppSession {
  // con que entro
  static SessionType get type {
    if (CognitoAuth.instance.isLoggedIn) return SessionType.cognito;
    if (FirebaseAuth.instance.currentUser != null) return SessionType.firebase;
    return SessionType.none;
  }

  // puede subir comentar y dar like
  static bool get canWrite => type == SessionType.cognito;
}
