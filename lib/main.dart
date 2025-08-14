// 1. IMPORTACIONES NECESARIAS
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // Importación OBLIGATORIA para Firebase
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart'; // Importación generada por FlutterFire

// Importa tus pantallas (asegúrate de que las rutas sean correctas)
import 'package:ubirepuesto/login_screen.dart';
import 'package:ubirepuesto/client_dashboard_screen.dart';

// =======================================================================
// 2. FUNCIÓN main() - EL VERDADERO PUNTO DE ENTRADA Y CAUSA DEL ERROR
// =======================================================================
// Esta es la función que se ejecuta PRIMERO. Si algo falla aquí, la app no arranca.
Future<void> main() async {
  // PASO OBLIGATORIO 1: Asegura que los bindings de Flutter estén listos
  // antes de llamar a cualquier código nativo (como el de Firebase).
  WidgetsFlutterBinding.ensureInitialized();

  // PASO OBLIGATORIO 2: Inicializa Firebase.
  // Esta línea es la que conecta tu app con tu proyecto de Firebase.
  // Si esta línea falla, es porque tu configuración de Firebase (el archivo google-services.json en Android) está mal.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // NOTA: Si tienes OTRA inicialización (como Geolocator), iría aquí.
  // Si el error persiste, comenta cualquier otra línea que tengas en esta función.

  // PASO FINAL: Una vez que todo se ha inicializado correctamente,
  // se ejecuta tu aplicación con el widget que ya me habías mostrado.
  runApp(const MyApp());
}


// =======================================================================
// 3. TU WIDGET MyApp - ESTE CÓDIGO YA ESTABA BIEN
// =======================================================================
// Este código solo se ejecuta si la función main() de arriba tuvo éxito.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ubirepuesto',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Si hay un usuario con sesión iniciada, muestra el Dashboard
          if (snapshot.hasData) {
            return const ClientDashboardScreen();
          }
          // Si NO hay usuario, muestra la pantalla de Login
          else {
            return const LoginScreen();
          }
        },
      ),
    );
  }
}