import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_ui_localizations/firebase_ui_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/video_provider.dart';
import 'screens/login_screen.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'firebase_options.dart';
import 'screens/auth_gate.dart';
import 'services/cognito_auth.dart';
import 'services/profile_service.dart';

void main() async {
  // inicia firebase
  WidgetsFlutterBinding.ensureInitialized();

  // conectar app
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // sesion cognito
  await CognitoAuth.instance.load();

  // nombre del perfil
  if (CognitoAuth.instance.isLoggedIn) ProfileService().get().ignore();

  runApp(
    ChangeNotifierProvider(
      create: (_) => VideoProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyCilinder',
      debugShowCheckedModeBanner: false,

      // espanol
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: const [
        FirebaseUILocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // colores
      theme: ThemeData(
        // color principal
        colorScheme: ColorScheme.fromSeed(
          seedColor: Color(0xFF6B6B6B),
          primary: Color(0xFF1E1E1E),
        ),
        scaffoldBackgroundColor: Color(0xFFF4EFE6),

        // barra arriba
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF4EFE6),
          foregroundColor: Color(0xFF1E1E1E),
          elevation: 0,
          scrolledUnderElevation: 0,
        ),

        // campos
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Color(0xFFEAE4D9),
          hintStyle: const TextStyle(color: Color(0xFF7A746B)),
          labelStyle: const TextStyle(color: Color(0xFF7A746B)),
          floatingLabelStyle: const TextStyle(color: Color(0xFF1E1E1E)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFD9D2C5)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF6B6B6B)),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.redAccent),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.redAccent),
          ),
        ),

        // boton
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF2B2B2B),
            foregroundColor: Colors.white,
            elevation: 0,
            minimumSize: const Size(64, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),

        // botones borde
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: Color(0xFF1E1E1E),
            side: const BorderSide(color: Color(0xFFD9D2C5)),
            minimumSize: const Size(64, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),

        // botones texto
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: Color(0xFF1E1E1E),
          ),
        ),
      ),

      home: const AuthGate(),
    );
  }
}
